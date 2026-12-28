// Sahnenin hareketi. noel-baba/noel_baba.swift içindeki Scene.tick ve Village.update ile aynı; biri değişirse öbürü de değişmeli.
// Koordinatlar Mac sürümündeki gibi: y yukarı, açılar radyan ve saat yönünün tersine.
using System;
using System.Collections.Generic;
using static System.Math;

enum Evre { It, Kay, Fren, Don, Sendele, Dus, Otur, Bin }
enum Savas { Bekle, Egil, Geril, At, Sakin, Irkil }

/// Çocuk pozu.
struct Poz { public double X, Y, Yon, KolO, KolA, BacakO, BacakA, Bas, Comel, Egim, Zipla; }

sealed class Top { public double X0, Y0, X1, Y1, Tepe, T, Sure, X, Y; public int Hedef; public bool Isabet; }

sealed class Tane { public double X, Y, Vx, Vy, Ax, Ay, R, Alfa, Solma, Omur; }

sealed class Sahne
{
    public const double Boy = 120, Olcek = 0.72;
    readonly Random rnd = new Random();
    double R(double a, double b) => a + rnd.NextDouble() * (b - a);

    public static double Zemin(double x) => 14 + 4 * Sin(x / 95) + 2.5 * Sin(x / 37 + 1.3) + 2 * Sin(x / 213 + 0.7);
    static double Egim(double x) => (Zemin(x + 2) - Zemin(x - 2)) / 4;

    public double En, Saat;
    public bool KarVar = true;

    // Noel Baba
    public double X = 200, V, Yon = 1, Cevir = 1, Yatis, Disari, Sek, Zipla, Tekme, KolO, KolA;
    public double EgimAcisi => Atan(Egim(X));
    public Evre Evre = Evre.It;
    double t, puskur;
    public double Savrulma = -58;   // düşünce kızağa göre nereye: -58 arkaya, 72 öne
    // Noel Baba'nın peşinden yuvarlanıp büyüyen kar topu (yarıçap 0: yok)
    public double CigR, CigX, CigAci;
    double cigV, cigYon, cigSira;   // cigSira: sonraki kar topunun saati (sn)

    // köy
    public double KardanX, SavasX, TopX, TopR;
    public readonly Poz[] Cocuk = new Poz[4];   // sıvazlayan, yuvarlayan, iki savaşçı
    readonly Savas[] sDurum = new Savas[2];
    readonly double[] sT = new double[2], sBekle = { 1.2, 2.4 };
    public readonly List<Top> Toplar = new List<Top>();
    double pufX, pufY, puf;

    public readonly List<Tane> Kar = new List<Tane>(), Serpinti = new List<Tane>();
    double karBorc, puskurBorc, pufBorc;

    public Sahne() { cigSira = R(15, 30); }

    public void Yerles(double en)
    {
        En = en;
        KardanX = Round(en * 0.30); SavasX = Round(en * 0.70);
        Toplar.Clear(); Kar.Clear(); CigR = 0;
        X = Min(Max(X, 80), en - 80);
    }

    public void Adim(double dt)
    {
        dt = Min(dt, 1.0 / 20);
        t += dt; Saat += dt;
        const double pay = 70;
        double ivme = 0, hedefPuskur = 0, hedefYatis = 0;
        KolO = 0.5; KolA = -0.5; Sek = Zipla = Tekme = 0;
        bool kenar = (Yon > 0 && X > En - pay - V * V / 500) || (Yon < 0 && X < pay + V * V / 500);

        switch (Evre)
        {
            case Evre.It: // öne arkaya sallanıp kızağı hızlandırır
                ivme = Yon * 420;
                double s = Sin(t * 11);
                KolO = 1.3 - 0.5 * s; KolA = 1.0 - 0.5 * s;
                Sek = Abs(s) * 1.2;
                hedefYatis = -0.12 - 0.16 * s;
                if (t > 0.9 || Abs(V) > 300) Gec(Evre.Kay);
                if (kenar) Gec(Evre.Fren);
                break;
            case Evre.Kay:
                ivme = -V * 0.25;
                KolO = 2.3 + 0.35 * Sin(Saat * 5); KolA = 1.1 + 0.1 * Sin(Saat * 3 + 1);
                hedefYatis = 0.08;
                if (kenar) Gec(Evre.Fren);
                else if (Abs(V) < 90) Gec(Evre.It);
                else if (t > 0.6 && rnd.NextDouble() < dt * 0.22) Gec(Evre.Sendele);
                else if (CigR == 0 && Saat > cigSira && Abs(V) > 120 && (Yon > 0 ? En - X : X) > En * 0.6)
                {
                    CigR = 2; cigYon = Yon; CigX = X - Yon * 130; cigV = Abs(V) * 0.7;
                    cigSira = Saat + R(150, 300);
                }
                break;
            case Evre.Fren:
                ivme = -V * 2.6;
                KolO = 1.6; KolA = 0.9;
                hedefYatis = 0.28;
                hedefPuskur = Min(Abs(V), 250) / 250 * 160;
                if (Abs(V) < 12) { V = 0; Gec(Evre.Don); }
                break;
            case Evre.Don:
                double k = Min(t / 0.35, 1);
                Cevir = Yon * Cos(k * PI);
                Sek = Sin(k * PI) * 6;
                KolO = 2.4; KolA = 2.0;
                if (k >= 1) { Yon = -Yon; Cevir = Yon; Gec(Evre.It); }
                break;
            case Evre.Sendele:
                ivme = -V * 0.35;
                hedefYatis = Sin(t * 15) * 0.38 * Max(0, 1 - t / 1.6);
                KolO = 1.8 + Sin(t * 22) * 1.1; KolA = 1.6 + Cos(t * 19) * 1.1;
                hedefPuskur = 30;
                if (kenar) Gec(Evre.Fren);
                else if (t > 1.6) Gec(Evre.It);
                break;
            case Evre.Dus: // yalnız kar topu çarpınca: kızaktan karın üstüne düşer
                ivme = -V * 2.5;
                k = Min(t / 0.45, 1);
                Disari = k; Zipla = Sin(k * PI) * (Savrulma > 0 ? 34 : 16);
                hedefYatis = Savrulma > 0 ? -0.5 : 0.3;
                KolO = 2.6; KolA = 2.2; Tekme = Sin(t * 20) * 0.3;
                hedefPuskur = 60;
                if (k >= 1) { Gec(Evre.Otur); puskur = 420; }
                break;
            case Evre.Otur:
                ivme = -V * 6;
                hedefYatis = 0.18 + Sin(t * 9) * 0.05;
                KolO = 0.9 + Sin(t * 6) * 0.3; KolA = 0.6; Tekme = Sin(t * 8) * 0.15;
                if (t > 1.3 && Abs(V) < 5) Gec(Evre.Bin);
                break;
            case Evre.Bin: // zıplayıp kızağa geri biner
                k = Min(t / 0.5, 1);
                Disari = 1 - k; Zipla = Sin(k * PI) * 26;
                KolO = 2.4; KolA = 2.0;
                if (k >= 1) { Disari = 0; Gec(Evre.It); }
                break;
        }

        // eğim etkisi: yokuş aşağı hızlanır
        V += (ivme - Egim(X) * 260) * dt;
        V = Max(Min(V, 340), -340);
        if (Evre == Evre.Don) V = 0;
        X += V * dt;
        if (X < 40) { X = 40; V = Abs(V) * 0.3; }
        if (X > En - 40) { X = En - 40; V = -Abs(V) * 0.3; }
        Yatis += (hedefYatis - Yatis) * Min(1, dt * 10);

        puskur = puskur > hedefPuskur ? Max(hedefPuskur, puskur * 0.9) : hedefPuskur;
        if (Koy(dt)) // kar topu isabet etti: sendele!
        {
            if (Evre == Evre.It || Evre == Evre.Kay) Gec(Evre.Sendele);
            V *= 0.6;
        }
        CigYuvarla(dt);
        Parcaciklar(dt);
    }

    /// Kar topu yol aldıkça büyür ve hızlanır; yetişince dağılır, Noel Baba'yı yuvarlandığı yöne fırlatır.
    void CigYuvarla(double dt)
    {
        if (CigR == 0) return;
        cigV = Min(cigV + 50 * dt, 460);
        CigX += cigYon * cigV * dt;
        CigR = Min(CigR + cigV * dt * 0.025, 17);
        CigAci -= cigYon * cigV * dt / CigR;
        if (cigYon * (X - CigX) >= 42 * Olcek + CigR) return; // kızağın arkasına değdi
        Puf(CigX, Zemin(CigX) + CigR, 6);
        CigR = 0;
        Cevir = Yon;
        double inis = X + cigYon * 72 * Olcek; // ekranın dışına düşecekse öbür yana
        Savrulma = (cigYon == Yon) == (inis > 30 && inis < En - 30) ? 72 : -58;
        V = cigYon * Max(Abs(V), 200);
        Gec(Evre.Dus);
    }

    void Gec(Evre e) { Evre = e; t = 0; }

    void Puf(double x, double y, double miktar) { pufX = x; pufY = y; puf = miktar; }

    /// Çocuklar ve kar topu savaşı. Noel Baba'ya isabet olursa true döner.
    bool Koy(double dt)
    {
        bool Yakin(double x) => Abs(X - x) < 75;

        // kardan adamı sıvazlayan çocuk
        double px = KardanX - 21, el = Sin(Saat * 7), w = Sin(Saat * 12);
        if (Yakin(px))
            Cocuk[0] = new Poz { X = px, Y = Zemin(px) + 1, Yon = X < px ? -1 : 1, KolO = 2.6 + w * 0.4, KolA = 0.3, Bas = 0.1, Zipla = Max(0, Sin(Saat * 9)) * 2 };
        else
        {
            Cocuk[0] = new Poz { X = px, Y = Zemin(px) + 1, Yon = 1, KolO = 1.7 + el * 0.35, KolA = 1.2 + el * 0.2, Bas = -0.05 + el * 0.04 };
            if (el > 0.97) Puf(KardanX - 7, Zemin(KardanX) + 28, 0.25);
        }

        // kar topu yuvarlayan çocuk
        TopX = KardanX + 62 + 34 * Sin(Saat * 0.55);
        TopR = 6.5 + 2.2 * (0.5 + 0.5 * Sin(Saat * 0.13));
        double yon = Cos(Saat * 0.55) >= 0 ? 1 : -1, rx = TopX - yon * (TopR + 7);
        if (Yakin(rx) && Abs(V) > 20)
            Cocuk[1] = new Poz { X = rx, Y = Zemin(rx), Yon = X < rx ? -1 : 1, KolO = 2.7 + w * 0.4, KolA = 2.5 - w * 0.4, Zipla = Max(0, Sin(Saat * 10)) * 2.5 };
        else
        {
            double adim = Sin(Saat * 6);
            Cocuk[1] = new Poz { X = rx, Y = Zemin(rx), Yon = yon, KolO = 1.35, KolA = 1.25, BacakO = 0.35 * adim, BacakA = -0.35 * adim, Egim = -0.22, Zipla = Abs(adim) * 0.8 };
        }

        // kar topu savaşı
        for (int k = 0; k < 2; k++)
        {
            double yn = k == 0 ? 1 : -1, kx = SavasX - yn * 62;
            sT[k] += dt;
            var p = new Poz { X = kx, Y = Zemin(kx), Yon = yn, KolO = 0.4, KolA = -0.3 };
            switch (sDurum[k])
            {
                case Savas.Bekle:
                    double b = Sin(Saat * 3 + k);
                    p.KolO = 0.5 + b * 0.1; p.KolA = -0.4; p.Zipla = Max(0, b) * 0.6;
                    if (sT[k] > sBekle[k]) SavasGec(k, Savas.Egil);
                    break;
                case Savas.Egil:
                    p.Comel = Min(1, sT[k] / 0.15); p.KolO = -0.2; p.KolA = 0.2; p.Egim = -0.35;
                    if (sT[k] > 0.45) SavasGec(k, Savas.Geril);
                    break;
                case Savas.Geril:
                    p.KolO = -1.2 - 1.4 * Min(1, sT[k] / 0.25); p.KolA = 0.9; p.Egim = 0.15;
                    if (sT[k] > 0.3) { SavasGec(k, Savas.At); TopAt(k); }
                    break;
                case Savas.At:
                    p.KolO = -2.6 + 4.6 * Min(1, sT[k] / 0.12); p.KolA = -0.6; p.Egim = -0.25;
                    if (sT[k] > 0.4) { SavasGec(k, Savas.Bekle); sBekle[k] = R(0.6, 2.2); }
                    break;
                case Savas.Sakin:
                    p.Comel = sT[k] < 0 ? 0 : 1; p.KolO = 2.4; p.KolA = 2.2; p.Bas = 0.3;
                    if (sT[k] > 0.55) { SavasGec(k, Savas.Bekle); sBekle[k] = 0.4; }
                    break;
                case Savas.Irkil:
                    p.KolO = 2.8; p.KolA = 2.6; p.Egim = 0.35; p.Bas = 0.4; p.Zipla = Sin(Min(1, sT[k] / 0.3) * PI) * 3;
                    if (sT[k] > 0.6) { SavasGec(k, Savas.Bekle); sBekle[k] = 0.3; }
                    break;
            }
            Cocuk[2 + k] = p;
        }

        // uçan toplar
        bool vuruldu = false;
        for (int i = Toplar.Count - 1; i >= 0; i--)
        {
            var b = Toplar[i];
            b.T += dt / b.Sure;
            double u = Min(b.T, 1);
            if (b.Hedef == 2) { b.X1 += V * dt; b.Y1 = Zemin(X) + 40 * Olcek; } // Noel Baba'yı takip et
            b.X = b.X0 + (b.X1 - b.X0) * u;
            b.Y = b.Y0 + (b.Y1 - b.Y0) * u + b.Tepe * 4 * u * (1 - u);
            if (b.T < 1) continue;
            Toplar.RemoveAt(i);
            Puf(b.X, b.Y, b.Isabet ? 2.2 : 1.2);
            if (b.Hedef == 2) vuruldu = true;
            else if (b.Isabet && b.Hedef >= 0) SavasGec(b.Hedef, Savas.Irkil);
        }
        return vuruldu;
    }

    void SavasGec(int k, Savas s) { sDurum[k] = s; sT[k] = 0; }

    void TopAt(int k)
    {
        int oteki = 1 - k;
        double yn = k == 0 ? 1 : -1, sure = R(0.65, 0.85);
        double benX = SavasX - yn * 62, oX = SavasX + yn * 62, oY = Zemin(oX);
        var b = new Top { X0 = benX + yn * 7, Y0 = Zemin(benX) + 30, Tepe = R(26, 40), Sure = sure, Hedef = oteki, Isabet = rnd.NextDouble() < 0.55 };
        if (Abs(X - SavasX) < 70 && rnd.NextDouble() < 0.7)
        {
            b.Hedef = 2; b.Isabet = true;
            b.X1 = X + V * sure; b.Y1 = Zemin(b.X1) + 40 * Olcek;
        }
        else if (b.Isabet && rnd.NextDouble() < 0.35) // öteki eğilir, top arkasına düşer
        {
            b.Isabet = false; sDurum[oteki] = Savas.Sakin; sT[oteki] = -sure + 0.3;
            b.X1 = oX + yn * 30; b.Y1 = Zemin(b.X1);
        }
        else if (b.Isabet) { b.X1 = oX; b.Y1 = oY + 32; }
        else { b.Hedef = -1; b.X1 = oX - yn * R(18, 40); b.Y1 = Zemin(b.X1); }
        b.X = b.X0; b.Y = b.Y0;
        Toplar.Add(b);
    }

    void Parcaciklar(double dt)
    {
        if (!KarVar) { Kar.Clear(); karBorc = 0; }
        else for (karBorc += En / 70 * dt; karBorc >= 1; karBorc--)
        {
            double a = -PI / 2 + R(-0.2, 0.2), h = R(10, 26);
            Kar.Add(new Tane { X = R(0, En), Y = Boy + 4, Vx = Cos(a) * h, Vy = Sin(a) * h, Ax = 3, Ay = -2, R = 4 * R(0.15, 0.85), Alfa = 1, Solma = 0.08, Omur = 7 });
        }
        double yon = V >= 0 ? PI * 0.8 : PI * 0.2;
        for (puskurBorc += puskur * dt; puskurBorc >= 1; puskurBorc--)
        {
            double a = yon + R(-0.3, 0.3), h = R(30, 110);
            Serpinti.Add(new Tane { X = X + Yon * (Savrulma * Disari - 30 * (1 - Disari)) * Olcek, Y = Zemin(X) + 2, Vx = Cos(a) * h, Vy = Sin(a) * h, Ay = -260, R = 3.5 * R(0.2, 1), Alfa = 1, Solma = 1.3, Omur = R(0.4, 1) });
        }
        for (pufBorc += 120 * puf * dt; pufBorc >= 1; pufBorc--)
        {
            double a = R(0, 2 * PI), h = R(20, 70);
            Serpinti.Add(new Tane { X = pufX, Y = pufY, Vx = Cos(a) * h, Vy = Sin(a) * h, Ay = -160, R = 3 * R(0.2, 0.8), Alfa = 1, Solma = 1.8, Omur = R(0.3, 0.7) });
        }
        puf = Max(0, puf - dt * 6);
        foreach (var l in new[] { Kar, Serpinti })
        {
            foreach (var p in l)
            {
                p.Vx += p.Ax * dt; p.Vy += p.Ay * dt; p.X += p.Vx * dt; p.Y += p.Vy * dt;
                p.Alfa -= p.Solma * dt; p.Omur -= dt;
            }
            l.RemoveAll(p => p.Omur <= 0 || p.Alfa <= 0);
        }
    }

    /// Öz denetim: 20 dakikalık hareketi hızlıca oynatır; her evre görülmeli, Noel Baba ekranda kalmalı.
    public static string Dene()
    {
        foreach (double en in new[] { 1280.0, 1920, 3440 })
        {
            var s = new Sahne();
            var gorulen = new HashSet<Evre>();
            int carpma = 0; double onceki = 0;
            s.Yerles(en);
            for (int i = 0; i < 60 * 60 * 20; i++)
            {
                var once = s.Evre;
                s.Adim(1 / 60.0);
                gorulen.Add(s.Evre);
                if (s.Evre == Evre.Dus && once != Evre.Dus && !(onceki > 0 && s.CigR == 0)) return "Noel Baba kar topu olmadan düştü";
                if (onceki > 0 && s.CigR == 0)
                {
                    carpma++;
                    if (s.Evre != Evre.Dus) return "kar topu çarptı ama Noel Baba düşmedi";
                    if (onceki < 6) return $"kar topu büyümeden çarptı: r={onceki}";
                }
                onceki = s.CigR;
                if (!(s.X >= 40 && s.X <= en - 40 && Abs(s.V) <= 340)) return $"Noel Baba ekrandan çıktı: en={en} x={s.X} v={s.V}";
                if (s.Kar.Count > en / 5 || s.Serpinti.Count > 400 || s.Toplar.Count > 4) return $"birikme: {s.Kar.Count} {s.Serpinti.Count} {s.Toplar.Count}";
                if (s.Evre != Evre.Dus && s.Evre != Evre.Otur && s.Evre != Evre.Bin && s.Disari != 0) return "Noel Baba kızağın dışında kaldı";
            }
            if (carpma < 2 || carpma > 9) return $"20 dakikada {carpma} kar topu";
            if (gorulen.Count != 8) return $"görülen evre: {string.Join(",", gorulen)}";
        }
        return null;
    }
}
