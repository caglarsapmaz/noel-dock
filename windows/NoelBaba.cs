// Noel Baba, Windows: görev çubuğunun hemen üstünde karda kızakla kayar.
// Tıklamaları engellemez; saatin yanındaki simgeden gizlenir/kapatılır.
// Komut satırı: --dene (öz denetim), --kare <klasör> [aralık] [adet] (sahneyi PNG olarak kaydeder).
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using Microsoft.Win32;
using WF = System.Windows.Forms;

/// Mac sürümünden dışa aktarılan çizim parçaları.
sealed class Parca
{
    ImageSource resim; Rect yer; double ex, ey;
    static readonly Dictionary<string, Parca> hepsi = Yukle();

    static Dictionary<string, Parca> Yukle()
    {
        double dpi;
        using (var g = System.Drawing.Graphics.FromHwnd(IntPtr.Zero)) dpi = g.DpiX / 96;
        var d = new Dictionary<string, Parca>();
        var asm = Assembly.GetExecutingAssembly();
        using var liste = new StreamReader(asm.GetManifestResourceStream("liste.txt"));
        for (string satir; (satir = liste.ReadLine()) != null;)
        {
            if (satir.StartsWith("#")) continue;
            var a = satir.Split(' ');
            var n = new double[6];
            for (int i = 0; i < 6; i++) n[i] = double.Parse(a[i + 1], CultureInfo.InvariantCulture);
            using var png = asm.GetManifestResourceStream(a[0] + ".png");
            // ekrana yakın boyda açılır: her karede büyük resmi küçültmek kasar
            var r = new BitmapImage();
            r.BeginInit();
            r.StreamSource = png; r.CacheOption = BitmapCacheOption.OnLoad;
            r.DecodePixelWidth = (int)Math.Ceiling(n[2] * Math.Min(3, 1.5 * dpi));
            r.EndInit(); r.Freeze();
            d[a[0]] = new Parca { resim = r, yer = new Rect(n[0], n[1], n[2], n[3]), ex = n[4], ey = n[5] };
        }
        return d;
    }

    /// Parçayı ekseni etrafında döndürüp çizer. Dünya y-yukarı olduğu için resim kendi içinde ters çevrilir.
    public static void Ciz(DrawingContext dc, string ad, double aci = 0)
    {
        var p = hepsi[ad];
        var m = new Matrix(1, 0, 0, -1, 0, 2 * p.yer.Y + p.yer.Height);
        m.RotateAt(aci * 180 / Math.PI, p.ex, p.ey);
        dc.PushTransform(new MatrixTransform(m));
        dc.DrawImage(p.resim, p.yer);
        dc.Pop();
    }
}

sealed class Tuval : FrameworkElement
{
    public readonly Sahne S = new Sahne();
    ImageSource zemin;
    const double ZeminBoy = 36;
    readonly Brush[] kar = new Brush[11];
    readonly Brush topGolge = Dondur(new SolidColorBrush(Color.FromArgb(70, 0x1B, 0x2A, 0x44)));

    static T Dondur<T>(T f) where T : Freezable { f.Freeze(); return f; }

    public Tuval()
    {
        RenderOptions.SetBitmapScalingMode(this, BitmapScalingMode.Linear);
        for (int i = 0; i <= 10; i++)
        {
            var b = new RadialGradientBrush { Opacity = i / 10.0 };
            b.GradientStops.Add(new GradientStop(Colors.White, 0.35));
            b.GradientStops.Add(new GradientStop(Color.FromArgb(0, 255, 255, 255), 1));
            kar[i] = Dondur(b);
        }
    }

    public void Yerles(double en)
    {
        Width = en; Height = Sahne.Boy;
        S.Yerles(en);
        var cizgi = new List<Point>();
        for (double x = 0; x < en + 4; x += 4) cizgi.Add(new Point(x, Sahne.Zemin(x)));
        StreamGeometry Yap(bool dolu)
        {
            var g = new StreamGeometry();
            using (var c = g.Open())
            {
                c.BeginFigure(dolu ? new Point(0, 0) : cizgi[0], dolu, dolu);
                c.PolyLineTo(cizgi, true, true);
                if (dolu) c.LineTo(new Point(cizgi[cizgi.Count - 1].X, 0), true, false);
            }
            return Dondur(g);
        }
        var r = new LinearGradientBrush { MappingMode = BrushMappingMode.Absolute, StartPoint = new Point(0, 18), EndPoint = new Point(0, 0) };
        r.GradientStops.Add(new GradientStop(Colors.White, 0));
        r.GradientStops.Add(new GradientStop(Color.FromRgb(0xEA, 0xF2, 0xFF), 0.47));
        r.GradientStops.Add(new GradientStop(Color.FromRgb(0xC6, 0xD8, 0xF2), 1));
        // gölgesiyle birlikte bir kez resme çizilir: her karede yeniden hesaplanmaz
        var v = new DrawingVisual();
        using (var dc = v.RenderOpen())
        {
            It(dc, new Matrix(1, 0, 0, -1, 0, ZeminBoy));
            var kenar = Yap(false);
            for (int i = 0; i < 3; i++) dc.DrawGeometry(null, new Pen(new SolidColorBrush(Color.FromArgb(26, 0x1B, 0x2A, 0x44)), 2 + 3 * i), kenar);
            dc.DrawGeometry(r, null, Yap(true));
            dc.Pop();
        }
        double dpi;
        using (var g = System.Drawing.Graphics.FromHwnd(IntPtr.Zero)) dpi = g.DpiX;
        var resim = new RenderTargetBitmap((int)Math.Ceiling(en * dpi / 96), (int)Math.Ceiling(ZeminBoy * dpi / 96), dpi, dpi, PixelFormats.Pbgra32);
        resim.Render(v);
        zemin = Dondur(resim);
    }

    static void It(DrawingContext dc, Matrix m) => dc.PushTransform(new MatrixTransform(m));
    static double Derece(double r) => r * 180 / Math.PI;

    void Taneler(DrawingContext dc, List<Tane> l)
    {
        foreach (var p in l) dc.DrawEllipse(kar[(int)(p.Alfa * 10)], null, new Point(p.X, p.Y), p.R, p.R);
    }

    protected override void OnRender(DrawingContext dc)
    {
        if (zemin == null) return;
        It(dc, new Matrix(1, 0, 0, -1, 0, Sahne.Boy)); // y yukarı
        Taneler(dc, S.Kar);
        dc.Pop();
        dc.DrawImage(zemin, new Rect(0, Sahne.Boy - ZeminBoy, zemin.Width, zemin.Height));
        It(dc, new Matrix(1, 0, 0, -1, 0, Sahne.Boy));
        for (int i = 0; i < (int)(S.En / 28); i++) // parıltılar
        {
            double x = i * 28 + i * 53 % 19, sure = 0.9 + i * 11 % 7 / 5.0, f = (S.Saat + i % 9 / 3.0) / sure % 2;
            dc.DrawEllipse(kar[(int)(9 * (f < 1 ? f : 2 - f))], null, new Point(x + 2, Sahne.Zemin(x) - 2 - i * 7 % 6), 2, 2);
        }
        Koy(dc);
        if (S.CigR > 0) YuvarlakCiz(dc, S.CigX, S.CigR, S.CigAci);
        Noel(dc);
        foreach (var b in S.Toplar)
        {
            dc.DrawEllipse(topGolge, null, new Point(b.X, b.Y - 1), 3.4, 3.4);
            dc.DrawEllipse(Brushes.White, null, new Point(b.X, b.Y), 2.6, 2.6);
        }
        Taneler(dc, S.Serpinti);
        dc.Pop();
    }

    void Koy(DrawingContext dc)
    {
        It(dc, new Matrix(1, 0, 0, 1, S.KardanX, Sahne.Zemin(S.KardanX) + 1));
        Parca.Ciz(dc, "kardanGovde");
        Parca.Ciz(dc, "kardanBas", Math.Sin(S.Saat * 1.3) * 0.06);
        dc.Pop();
        for (int i = 0; i < 4; i++)
        {
            var p = S.Cocuk[i];
            var m = Matrix.Identity;
            m.Rotate(Derece(p.Egim));
            m.Scale(1.15 * p.Yon, 1.15 * (1 - p.Comel * 0.22));
            m.Translate(p.X, p.Y + p.Zipla);
            It(dc, m);
            Parca.Ciz(dc, $"c{i}_bacakA", p.BacakA); Parca.Ciz(dc, $"c{i}_kolA", p.KolA); Parca.Ciz(dc, $"c{i}_govde");
            Parca.Ciz(dc, $"c{i}_bacakO", p.BacakO); Parca.Ciz(dc, $"c{i}_bas", p.Bas); Parca.Ciz(dc, $"c{i}_kolO", p.KolO);
            dc.Pop();
        }
        YuvarlakCiz(dc, S.TopX, S.TopR, -(S.TopX - S.KardanX) / S.TopR);
        foreach (double x in new[] { S.SavasX - 46, S.SavasX + 46 })
        {
            It(dc, new Matrix(1, 0, 0, 1, x, Sahne.Zemin(x) - 1)); Parca.Ciz(dc, "siper"); dc.Pop();
        }
    }

    static void YuvarlakCiz(DrawingContext dc, double x, double r, double aci)
    {
        var m = Matrix.Identity;
        m.Rotate(Derece(aci));
        m.Scale(r / 9, r / 9);
        m.Translate(x, Sahne.Zemin(x) + r);
        It(dc, m); Parca.Ciz(dc, "top"); dc.Pop();
    }

    void Noel(DrawingContext dc)
    {
        var kok = Matrix.Identity;
        kok.Scale(Sahne.Olcek, Sahne.Olcek);
        kok.Rotate(Derece(S.Yatis * 0.25));
        kok.Scale(S.Cevir, 1);
        kok.Rotate(Derece(S.EgimAcisi));
        kok.Translate(S.X, Sahne.Zemin(S.X) - 1 + S.Sek);
        It(dc, kok);
        var govde = Matrix.Identity; // kalçadan (0,22) döner; düşünce kızağın arkasına ya da önüne iner
        govde.RotateAt(Derece(S.Yatis), 0, 22);
        govde.Translate(S.Savrulma * S.Disari, -13 * S.Disari + S.Zipla);
        It(dc, govde);
        Parca.Ciz(dc, "bacakA", 1.4 - S.Tekme); Parca.Ciz(dc, "kolA", S.KolA); Parca.Ciz(dc, "govde");
        Parca.Ciz(dc, "bacakO", 1.4 + S.Tekme); Parca.Ciz(dc, "bas", Math.Sin(S.Saat * 2.2) * 0.06 - S.Yatis * 0.4); Parca.Ciz(dc, "kolO", S.KolO);
        dc.Pop();
        Parca.Ciz(dc, "kizak");
        dc.Pop();
    }
}

static class Win
{
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);

    static readonly HashSet<string> kabuk = new HashSet<string> { "Progman", "WorkerW", "Windows.UI.Core.CoreWindow", "XamlExplorerHostIslandWindow", "MultitaskingViewFrame" };

    /// Pencere ana ekranın tamamını kaplıyor mu (tam ekran video, oyun, sunum)?
    public static bool Kapliyor(IntPtr h)
    {
        if (h == IntPtr.Zero || !IsWindowVisible(h) || !GetWindowRect(h, out var r)) return false;
        var e = WF.Screen.PrimaryScreen.Bounds;
        if (r.L > e.Left || r.T > e.Top || r.R < e.Right || r.B < e.Bottom) return false;
        const int WS_CAPTION = 0xC00000; // görev çubuğu otomatik gizliyken büyütülmüş pencere tam ekran sayılmaz
        if (IsZoomed(h) && (GetWindowLong(h, -16) & WS_CAPTION) == WS_CAPTION) return false;
        var ad = new StringBuilder(64);
        GetClassName(h, ad, 64);
        return !kabuk.Contains(ad.ToString());
    }
}

sealed class Pencere : Window
{
    public readonly Tuval T = new Tuval();
    readonly DispatcherTimer bekci = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(250) };
    public bool Gizli, Kilitli;
    bool tamEkran, calisiyor;
    public bool Mesgul => Kilitli || tamEkran;
    IntPtr kaplayan;
    // pilde 30 kare: Rendering olayı kare atlayınca düzensizleşir, bu yüzden ayrı zamanlayıcı
    readonly DispatcherTimer pilSaati = new DispatcherTimer(DispatcherPriority.Render) { Interval = TimeSpan.FromMilliseconds(30) }; // 15,6 ms adımlarla ~31 ms olur; 33 yazınca 47 oluyor
    readonly System.Diagnostics.Stopwatch saat = System.Diagnostics.Stopwatch.StartNew();
    bool pilde;
    TimeSpan son;
    Rect alan;

    public Pencere()
    {
        Title = "Noel Dock";
        WindowStyle = WindowStyle.None; ResizeMode = ResizeMode.NoResize;
        AllowsTransparency = true; Background = Brushes.Transparent;
        Topmost = true; ShowInTaskbar = false; ShowActivated = false; Focusable = false; IsHitTestVisible = false;
        Content = T;
        SourceInitialized += (s, e) =>
        {
            var h = new WindowInteropHelper(this).Handle; // tıklamalar alttaki pencereye geçer, Alt+Tab'da görünmez
            Win.SetWindowLong(h, -20, Win.GetWindowLong(h, -20) | 0x20 | 0x80 | 0x08000000);
        };
        pilSaati.Tick += Kare;
        bekci.Tick += (s, e) => Denetle();
        bekci.Start();
        Yerles();
        Uygula();
    }

    void Yerles()
    {
        alan = SystemParameters.WorkArea; // ana ekran, görev çubuğu hariç
        Left = alan.Left; Width = alan.Width; Height = Sahne.Boy; Top = alan.Bottom - Sahne.Boy;
        T.Yerles(alan.Width);
    }

    /// Görev çubuğu/ekran değişimi, tam ekran ve pil denetimi.
    void Denetle()
    {
        if (SystemParameters.WorkArea != alan) Yerles();
        bool p = SystemParameters.PowerLineStatus == PowerLineStatus.Offline;
        if (p != pilde) { pilde = p; Dongu(); }
        var on = Win.GetForegroundWindow();
        if (on == IntPtr.Zero) return; // pencere geçişi sürüyor
        if (Win.Kapliyor(on)) kaplayan = on;
        else if (WF.Screen.FromHandle(on).Primary || !Win.Kapliyor(kaplayan)) kaplayan = IntPtr.Zero; // başka ekrana geçince video hâlâ açık olabilir
        bool k = kaplayan != IntPtr.Zero;
        if (k != tamEkran) { tamEkran = k; Uygula(); }
    }

    /// Gizliyken kare çizilmez.
    public void Uygula()
    {
        bool goster = !Gizli && !Kilitli && !tamEkran;
        if (goster == calisiyor) return;
        calisiyor = goster;
        if (goster) Show(); else Hide();
        Dongu();
    }

    void Dongu()
    {
        CompositionTarget.Rendering -= Kare; pilSaati.Stop();
        if (!calisiyor) return;
        if (pilde) pilSaati.Start(); else CompositionTarget.Rendering += Kare;
    }

    void Kare(object s, EventArgs e)
    {
        var simdi = saat.Elapsed;
        double dt = (simdi - son).TotalSeconds;
        if (dt < 0.0085) return; // 120 Hz ve üstü ekranda kare atla
        son = simdi;
        T.S.Adim(dt);
        T.InvalidateVisual();
    }
}

/// Ekranın ortasında çıkan güncelleme penceresi; Mac sürümündeki UpdateWindow ile aynı ölçü ve renkler.
sealed class GuncellemePenceresi : Window
{
    static Brush Renk(uint r) => new SolidColorBrush(Color.FromRgb((byte)(r >> 16), (byte)(r >> 8), (byte)r));

    public GuncellemePenceresi(string baslik, string aciklama, string indir, string sonra)
    {
        Title = "Noel Dock";
        WindowStyle = WindowStyle.None; ResizeMode = ResizeMode.NoResize;
        AllowsTransparency = true; Background = Brushes.Transparent;
        Topmost = true; WindowStartupLocation = WindowStartupLocation.CenterScreen;
        SizeToContent = SizeToContent.WidthAndHeight;
        FontFamily = new FontFamily("Segoe UI");
        MouseLeftButtonDown += (s, e) => DragMove();

        var resim = new BitmapImage();
        using (var png = Assembly.GetExecutingAssembly().GetManifestResourceStream("bildirim.png"))
        {
            resim.BeginInit(); resim.StreamSource = png; resim.CacheOption = BitmapCacheOption.OnLoad; resim.EndInit();
        }
        var tuslar = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Center, Margin = new Thickness(0, 24, 0, 0) };
        tuslar.Children.Add(Tus(sonra, 0xE8EFF9, 0x1B2A44, false));
        tuslar.Children.Add(Tus(indir, 0xD7182A, 0xFFFFFF, true));

        var ic = new StackPanel();
        ic.Children.Add(new Border { Height = 220, CornerRadius = new CornerRadius(22, 22, 0, 0), Background = new ImageBrush(resim) });
        ic.Children.Add(Yazi(baslik, 25, FontWeights.Bold, 0x1B2A44, 10));
        ic.Children.Add(Yazi(aciklama, 15, FontWeights.Normal, 0x5A6B85, 6));
        ic.Children.Add(tuslar);
        var kart = new Grid { Width = 520, Height = 400, Margin = new Thickness(30) };
        // gölge ayrı katmanda: içeriğe uygulanırsa yazılar bulanıklaşır
        kart.Children.Add(new Border { CornerRadius = new CornerRadius(22), Background = Brushes.White, Effect = new System.Windows.Media.Effects.DropShadowEffect { BlurRadius = 28, ShadowDepth = 6, Direction = 270, Opacity = 0.35 } });
        kart.Children.Add(ic);
        Content = kart;
    }

    static TextBlock Yazi(string s, double boy, FontWeight kalinlik, uint renk, double ust) => new TextBlock
    {
        Text = s, FontSize = boy, FontWeight = kalinlik, Foreground = Renk(renk),
        TextAlignment = TextAlignment.Center, TextWrapping = TextWrapping.Wrap, Margin = new Thickness(32, ust, 32, 0),
    };

    Button Tus(string s, uint zemin, uint yazi, bool indir)
    {
        var kutu = new FrameworkElementFactory(typeof(Border));
        kutu.SetValue(Border.CornerRadiusProperty, new CornerRadius(14));
        kutu.SetValue(Border.BackgroundProperty, Renk(zemin));
        var ic = new FrameworkElementFactory(typeof(ContentPresenter));
        ic.SetValue(HorizontalAlignmentProperty, HorizontalAlignment.Center);
        ic.SetValue(VerticalAlignmentProperty, VerticalAlignment.Center);
        kutu.AppendChild(ic);
        var b = new Button
        {
            Content = s, Width = 180, Height = 48, Margin = new Thickness(8, 0, 8, 0), FontSize = 16, FontWeight = FontWeights.SemiBold,
            Foreground = Renk(yazi), Cursor = System.Windows.Input.Cursors.Hand, IsDefault = indir, IsCancel = !indir,
            Template = new ControlTemplate(typeof(Button)) { VisualTree = kutu },
        };
        b.Click += (o, e) => { Close(); if (indir) System.Diagnostics.Process.Start(Guncelleme.Sayfa); };
        return b;
    }
}

static class Program
{
    static readonly bool turkce = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "tr";
    static string Yazi(string t, string e) => turkce ? t : e;

    const string Ayar = @"HKEY_CURRENT_USER\Software\NoelBaba", Acilis = @"Software\Microsoft\Windows\CurrentVersion\Run";
    static string Exe => Assembly.GetExecutingAssembly().Location;

    static bool AcilistaBaslar
    {
        get { using var k = Registry.CurrentUser.OpenSubKey(Acilis); return k?.GetValue("NoelBaba") is string y && y == $"\"{Exe}\""; }
        set
        {
            using var k = Registry.CurrentUser.CreateSubKey(Acilis);
            if (value) k.SetValue("NoelBaba", $"\"{Exe}\""); else k.DeleteValue("NoelBaba", false);
        }
    }

    [STAThread]
    static int Main(string[] args)
    {
        if (args.Length > 0 && args[0] == "--dene")
        {
            var hata = Sahne.Dene();
            Console.Error.WriteLine(hata ?? "tamam");
            return hata == null ? 0 : 1;
        }
        if (args.Length > 1 && args[0] == "--kare") return Kareler(args);

        using var tek = new Mutex(true, "NoelBaba.tek", out bool ilk);
        if (!ilk) return 0; // zaten açık

        // dosyanın adı ya da yeri değiştiyse açılış kaydı bu dosyaya taşınır (1.4'e kadar adı NoelBaba.exe idi)
        using (var acilisKaydi = Registry.CurrentUser.OpenSubKey(Acilis))
            if (acilisKaydi?.GetValue("NoelBaba") != null) AcilistaBaslar = true;

        // saydam pencerede ekran kartı yolu her kareyi geri kopyalar; yazılımla çizmek ölçümde 6 kat hafif
        RenderOptions.ProcessRenderMode = RenderMode.SoftwareOnly;
        var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
        var p = new Pencere();
        p.T.S.KarVar = !(Registry.GetValue(Ayar, "karYagisi", 1) is int k && k == 0);

        var menu = new WF.ContextMenuStrip();
        var gizle = menu.Items.Add(Yazi("Noel Baba'yı gizle", "Hide Santa"));
        gizle.Click += (s, e) =>
        {
            p.Gizli = !p.Gizli;
            gizle.Text = p.Gizli ? Yazi("Noel Baba'yı göster", "Show Santa") : Yazi("Noel Baba'yı gizle", "Hide Santa");
            p.Uygula();
        };
        var kar = new WF.ToolStripMenuItem(Yazi("Kar yağışı", "Snowfall")) { Checked = p.T.S.KarVar, CheckOnClick = true };
        kar.Click += (s, e) => { p.T.S.KarVar = kar.Checked; Registry.SetValue(Ayar, "karYagisi", kar.Checked ? 1 : 0); };
        var acilis = new WF.ToolStripMenuItem(Yazi("Açılışta başlat", "Launch at login")) { Checked = AcilistaBaslar };
        acilis.Click += (s, e) => { AcilistaBaslar = !AcilistaBaslar; acilis.Checked = AcilistaBaslar; };
        menu.Items.AddRange(new WF.ToolStripItem[] { kar, acilis, new WF.ToolStripSeparator() });
        menu.Items.Add(Yazi("Çıkış", "Quit")).Click += (s, e) => app.Shutdown();

        using var simge = new WF.NotifyIcon { Icon = System.Drawing.Icon.ExtractAssociatedIcon(Exe), Text = "Noel Dock", ContextMenuStrip = menu, Visible = true };
        string duyurulan = null;
        void SurumBak() => Guncelleme.Bak(yeni => p.Dispatcher.BeginInvoke(new Action(() =>
        {
            var yazi = Yazi($"Yeni sürüm var: {yeni} (indir)", $"New version available: {yeni} (download)");
            if (menu.Items[0].Tag as string == "guncelleme") menu.Items[0].Text = yazi;
            else menu.Items.Insert(0, new WF.ToolStripMenuItem(yazi, null, (s, e) => System.Diagnostics.Process.Start(Guncelleme.Sayfa)) { Tag = "guncelleme" });
            // her sürüm açılış başına bir kez duyurulur; tam ekranda ya da kilitliyken sonraki kontrole kalır
            if (yeni == duyurulan || p.Mesgul) return;
            duyurulan = yeni;
            var pencere = new GuncellemePenceresi(Yazi($"Yeni sürüm geldi: {yeni}", $"New version: {yeni}"),
                Yazi("İndir, eskisinin yerine koy ve aç.", "Download it, replace the old one and open it."), Yazi("İndir", "Download"), Yazi("Sonra", "Later"));
            pencere.Show(); pencere.Activate();
        })));
        SurumBak();
        var saatlik = new DispatcherTimer { Interval = TimeSpan.FromHours(1) };
        saatlik.Tick += (s, e) => SurumBak();
        saatlik.Start();

        SystemEvents.SessionSwitch += (s, e) =>
        {
            bool gitti = e.Reason == SessionSwitchReason.SessionLock || e.Reason == SessionSwitchReason.ConsoleDisconnect || e.Reason == SessionSwitchReason.RemoteDisconnect;
            bool geldi = e.Reason == SessionSwitchReason.SessionUnlock || e.Reason == SessionSwitchReason.ConsoleConnect || e.Reason == SessionSwitchReason.RemoteConnect;
            if (gitti || geldi) p.Dispatcher.BeginInvoke(new Action(() => { p.Kilitli = gitti; p.Uygula(); }));
        };
        return app.Run();
    }

    static int Kareler(string[] a)
    {
        double ara = a.Length > 2 ? double.Parse(a[2], CultureInfo.InvariantCulture) : 0.35;
        int adet = a.Length > 3 ? int.Parse(a[3]) : 24;
        var t = new Tuval();
        t.Yerles(1920);
        Directory.CreateDirectory(a[1]);
        for (int n = 0; n < adet; n++)
        {
            for (double g = 0; g < ara; g += 1 / 60.0) t.S.Adim(1 / 60.0);
            t.InvalidateVisual();
            t.Measure(new Size(1920, Sahne.Boy)); t.Arrange(new Rect(0, 0, 1920, Sahne.Boy)); t.UpdateLayout();
            var zemin = new DrawingVisual();
            using (var dc = zemin.RenderOpen()) dc.DrawRectangle(new SolidColorBrush(Color.FromRgb(0x2B, 0x2F, 0x3A)), null, new Rect(0, 0, 1920, Sahne.Boy));
            var r = new RenderTargetBitmap(3840, 240, 192, 192, PixelFormats.Pbgra32);
            r.Render(zemin); r.Render(t);
            var e = new PngBitmapEncoder();
            e.Frames.Add(BitmapFrame.Create(r));
            using var f = File.Create(Path.Combine(a[1], $"kare{n}.png"));
            e.Save(f);
        }
        return 0;
    }
}
