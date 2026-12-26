using System;
using System.Collections.Generic;
using System.Globalization;

namespace ShuttleHud
{
    public struct V3
    {
        public double x, y, z;
        public V3(double a, double b, double c) { x = a; y = b; z = c; }
        public static V3 operator +(V3 a, V3 b) => new V3(a.x + b.x, a.y + b.y, a.z + b.z);
        public static V3 operator -(V3 a, V3 b) => new V3(a.x - b.x, a.y - b.y, a.z - b.z);
        public static V3 operator *(V3 a, double k) => new V3(a.x * k, a.y * k, a.z * k);
        public static double Dot(V3 a, V3 b) => a.x * b.x + a.y * b.y + a.z * b.z;
        public static V3 Cross(V3 a, V3 b) => new V3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
        public double Len => Math.Sqrt(Dot(this, this));
        public V3 Norm => this * (1 / Math.Max(1e-9, Len));
    }

    public struct Seg
    {
        public float x1, y1, x2, y2, w;
    }

    public struct Txt
    {
        public float x, y;
        public string s;
    }

    public class State
    {
        public int phase;
        public string mode = "";
        public double alphaCmd, bankCmd, flare, brakeCmd, brake;
        public bool flareOn;
        public V3 up, vel;
        public V3[] runway;
        public double keas, height, g;
        public int declutter;

        public static bool Read(string s, State t, out double elevation)
        {
            elevation = 0;
            var a = (s ?? "").Split(';');
            if (a.Length < 8) return false;
            var d = new double[8];
            for (int i = 0; i < 8; i++)
                if (i != 1 && !double.TryParse(a[i], NumberStyles.Float, CultureInfo.InvariantCulture, out d[i])) return false;
            t.phase = (int)d[0];
            t.mode = a[1];
            t.alphaCmd = d[2];
            t.bankCmd = d[3];
            t.flare = d[4];
            t.flareOn = t.phase == 3 || t.phase == 4;
            t.brakeCmd = d[5];
            t.brake = d[6];
            elevation = d[7];
            return t.phase > 0;
        }
    }

    public class Symbols
    {
        const double D = Math.PI / 180;
        const double XL = -13, XR = 13, YB = -18, YT = 4, FY = -7;
        public readonly List<Seg> segs = new List<Seg>();
        public readonly List<Txt> txts = new List<Txt>();

        void Raw(double x1, double y1, double x2, double y2, float w = 1)
        {
            segs.Add(new Seg { x1 = (float)x1, y1 = (float)y1, x2 = (float)x2, y2 = (float)y2, w = w });
        }

        void Line(double x1, double y1, double x2, double y2)
        {
            double t0 = 0, t1 = 1, dx = x2 - x1, dy = y2 - y1;
            double[] p = { -dx, dx, -dy, dy }, q = { x1 - XL, XR - x1, y1 - YB, YT - y1 };
            for (int i = 0; i < 4; i++)
            {
                if (Math.Abs(p[i]) < 1e-12) { if (q[i] < 0) return; continue; }
                double r = q[i] / p[i];
                if (p[i] < 0) t0 = Math.Max(t0, r); else t1 = Math.Min(t1, r);
            }
            if (t0 < t1) Raw(x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1);
        }

        void Text(double x, double y, string s)
        {
            txts.Add(new Txt { x = (float)x, y = (float)y, s = s });
        }

        static bool Plane(V3 v, out double x, out double y)
        {
            x = v.x / Math.Max(1e-9, v.z) / D;
            y = v.y / Math.Max(1e-9, v.z) / D;
            return v.z > 0.05 * v.Len;
        }

        void Line3(V3 a, V3 b)
        {
            double na = 0.05 * a.Len, nb = 0.05 * b.Len;
            if (a.z < na && b.z < nb) return;
            if (a.z < na) a = b + (a - b) * ((b.z - 1e-3 * b.Len) / Math.Max(1e-9, b.z - a.z));
            else if (b.z < nb) b = a + (b - a) * ((a.z - 1e-3 * a.Len) / Math.Max(1e-9, a.z - b.z));
            Plane(a, out double x1, out double y1);
            Plane(b, out double x2, out double y2);
            Line(x1, y1, x2, y2);
        }

        static double Lim(double v, double a, double b) => Math.Max(a, Math.Min(b, v));

        static string N(double v, string f = "0") => v.ToString(f, CultureInfo.InvariantCulture);

        void Tri(double x, double y, double dx, double dy)
        {
            double px = -dy * 0.55, py = dx * 0.55;
            Raw(x, y, x + dx + px, y + dy + py);
            Raw(x, y, x + dx - px, y + dy - py);
            Raw(x + dx + px, y + dy + py, x + dx - px, y + dy - py);
        }

        void Tape(double x, int side, double v, double step, int each, bool upward, Func<double, string> label)
        {
            const double deg = 2.4, half = 6;
            for (double k = Math.Ceiling(v / step - half / deg); k <= v / step + half / deg; k++)
            {
                if (k < 0) continue;
                double y = FY + (k - v / step) * deg * (upward ? 1 : -1);
                bool big = ((long)k) % each == 0;
                if (big) Text(x + side * 0.6, y, label(k * step));
                else Raw(x, y, x + side * 1.2, y);
            }
            Raw(x - side * 1.6, FY, x - side * 0.6, FY, 4);
        }

        static string Height(double h) => h >= 1000 ? N(h / 1000, "0.0") : N(h);

        public void Build(State s)
        {
            segs.Clear();
            txts.Clear();
            Raw(-0.8, 0, 0.8, 0);
            Raw(0, -0.8, 0, 0.8);
            if (s.declutter >= 3) return;

            bool land = s.phase >= 3, ground = s.phase >= 5;
            V3 up = s.up.Norm, vel = s.vel.Norm;
            double alpha = Math.Atan2(-vel.y, vel.z) / D;
            V3 n = (up - vel * V3.Dot(up, vel)).Norm;
            double bank = Math.Atan2(-n.x, n.y) / D;

            double fx = 0, fy = FY;
            if (land && !ground && Plane(vel, out double vx, out double vy))
            {
                fx = Lim(vx, XL + 3, XR - 3);
                fy = Lim(vy, YB + 3, YT - 2);
            }
            if (!ground)
            {
                if (land)
                {
                    for (int i = 0; i < 16; i++)
                        Raw(fx + 0.55 * Math.Cos(i * Math.PI / 8), fy + 0.55 * Math.Sin(i * Math.PI / 8),
                            fx + 0.55 * Math.Cos((i + 1) * Math.PI / 8), fy + 0.55 * Math.Sin((i + 1) * Math.PI / 8));
                }
                else
                {
                    Raw(fx - 0.55, fy - 0.55, fx + 0.55, fy - 0.55);
                    Raw(fx + 0.55, fy - 0.55, fx + 0.55, fy + 0.55);
                    Raw(fx + 0.55, fy + 0.55, fx - 0.55, fy + 0.55);
                    Raw(fx - 0.55, fy + 0.55, fx - 0.55, fy - 0.55);
                }
                Raw(fx - 1.6, fy, fx - 0.55, fy);
                Raw(fx + 0.55, fy, fx + 1.6, fy);
                Raw(fx, fy + 0.55, fx, fy + 1.4);

                double gx = fx + Lim(0.12 * Wrap(s.bankCmd - bank), -4, 4), gy = fy + Lim(s.alphaCmd - alpha, -4, 4);
                Raw(gx - 0.5, gy, gx, gy + 0.5);
                Raw(gx, gy + 0.5, gx + 0.5, gy);
                Raw(gx + 0.5, gy, gx, gy - 0.5);
                Raw(gx, gy - 0.5, gx - 0.5, gy);
                Text(fx - 3.2, fy - 1.3, N(s.g, "0.0") + "G");

                if (s.flareOn)
                {
                    double gamma = Math.Asin(Lim(V3.Dot(up, vel), -1, 1)) / D;
                    double ty = fy + s.flare - gamma;
                    if (ty > YB + 1.5)
                    {
                        ty = Math.Min(ty, fy + 4);
                        Tri(fx - 1.9, ty, -0.8, 0);
                        Tri(fx + 1.9, ty, 0.8, 0);
                    }
                }
            }

            V3 fd = new V3(0, FY * D, 1);
            V3 h0 = (fd - up * V3.Dot(fd, up)).Norm, r0 = V3.Cross(up, h0);
            V3 Dir(double az, double el) => (h0 * Math.Cos(az * D) + r0 * Math.Sin(az * D)) * Math.Cos(el * D) + up * Math.Sin(el * D);
            Line3(Dir(-14, 0), Dir(-2.5, 0));
            Line3(Dir(2.5, 0), Dir(14, 0));

            if (s.declutter < 2)
            {
                for (int e = -60; e <= 60; e += 5)
                {
                    if (e == 0 || !Plane(Dir(0, e), out double cx, out double cy) || cy < YB + 3.5 || cy > YT) continue;
                    foreach (int k in new[] { -1, 1 })
                    {
                        double a = 4.2 / Math.Cos(e * D), b = 6.6 / Math.Cos(e * D);
                        if (e > 0) Line3(Dir(k * a, e), Dir(k * b, e));
                        else
                        {
                            Line3(Dir(k * a, e), Dir(k * (a + (b - a) * 0.4), e));
                            Line3(Dir(k * (a + (b - a) * 0.6), e), Dir(k * b, e));
                        }
                        Line3(Dir(k * b, e), Dir(k * b, e + (e > 0 ? -0.6 : 0.6)));
                    }
                    if (Plane(Dir(7.3 / Math.Cos(e * D), e), out double lx, out double ly) && lx > XL && lx < XR && ly > YB + 1 && ly < YT - 1)
                        Text(lx, ly, Math.Abs(e).ToString());
                }
                Tape(-11.5, 1, s.keas, 5, 2, false, v => N(v));
                double st = s.height >= 2000 ? 250 : s.height >= 400 ? 50 : 10;
                Tape(10.3, 1, Math.Max(0, s.height), st, 2, true, Height);
            }
            else
            {
                Text(-9, FY, N(s.keas));
                Text(9, FY, Height(Math.Max(0, s.height)));
            }

            if (s.declutter < 1 && s.runway != null && s.runway.Length == 4)
                for (int i = 0; i < 4; i++) Line3(s.runway[i], s.runway[(i + 1) % 4]);

            Text(-6, -16.2, s.mode);
            const double sx = 2, sw = 6, sy = -16.2;
            Raw(sx, sy, sx + sw, sy);
            for (int i = 0; i <= 4; i++)
            {
                double t = i == 0 || i == 4 ? 0.6 : 0.3;
                Raw(sx + sw * i / 4, sy - t, sx + sw * i / 4, sy + t);
            }
            Tri(sx + sw * Lim(s.brake, 0, 1), sy + 0.1, 0, 0.8);
            Tri(sx + sw * Lim(s.brakeCmd, 0, 1), sy - 0.1, 0, -0.8);
        }

        static double Wrap(double a)
        {
            a = (a + 180) % 360;
            return a < 0 ? a + 180 : a - 180;
        }
    }
}
