using System.Globalization;
using UnityEngine;

namespace ShuttleHud
{
    public class UI_Link : UI_Control
    {
    }

    public class ModuleShuttleHud : PartModule
    {
        [KSPField(guiActive = true, guiName = "hud", advancedTweakable = true)]
        [UI_Link]
        public string hud = "";

        [KSPField]
        public string runway = "";

        static int declutter;
        readonly State state = new State();
        readonly Symbols symbols = new Symbols();
        string seen = "";
        float seenAt = -99, probeAt = -99;
        double elevation, alpha, bank, flare;
        double[] lat, lon, alt;
        bool uiHidden;
        Material mat;
        GUIStyle style;

        public override void OnStart(StartState st)
        {
            if (!HighLogic.LoadedSceneIsFlight) return;
            hud = "";
            var a = runway.Split(',');
            if (a.Length == 8)
            {
                lat = new double[4];
                lon = new double[4];
                for (int i = 0; i < 4; i++)
                {
                    lat[i] = double.Parse(a[2 * i], CultureInfo.InvariantCulture);
                    lon[i] = double.Parse(a[2 * i + 1], CultureInfo.InvariantCulture);
                }
            }
            GameEvents.onHideUI.Add(Hide);
            GameEvents.onShowUI.Add(Show);
        }

        void OnDestroy()
        {
            GameEvents.onHideUI.Remove(Hide);
            GameEvents.onShowUI.Remove(Show);
            if (mat != null) Destroy(mat);
        }

        void Hide() => uiHidden = true;

        void Show() => uiHidden = false;

        bool Visible => HighLogic.LoadedSceneIsFlight && !uiHidden && vessel != null && vessel == FlightGlobals.ActiveVessel
            && Time.time - seenAt < 3 && CameraManager.Instance != null
            && (Inside || CameraManager.Instance.currentCameraMode == CameraManager.CameraMode.Flight);

        static bool Inside => CameraManager.Instance.currentCameraMode == CameraManager.CameraMode.IVA;

        void Update()
        {
            if (!HighLogic.LoadedSceneIsFlight || hud == null) return;
            if (hud != seen)
            {
                seen = hud;
                seenAt = State.Read(hud, state, out elevation) ? Time.time : -99;
            }
            if (!Visible) return;
            if ((Input.GetKey(KeyCode.LeftAlt) || Input.GetKey(KeyCode.RightAlt)) && Input.GetKeyDown(KeyCode.H)) declutter = (declutter + 1) % 4;
            if (lat != null && Time.time - probeAt > 2)
            {
                probeAt = Time.time;
                Probe();
            }
        }

        void Probe()
        {
            if (alt == null) alt = new[] { elevation, elevation, elevation, elevation };
            for (int i = 0; i < 4; i++)
            {
                Vector3d top = vessel.mainBody.GetWorldSurfacePosition(lat[i], lon[i], elevation + 300);
                Vector3d down = (vessel.mainBody.position - top).normalized;
                alt[i] = Physics.Raycast(top, down, out RaycastHit hit, 600, 1 << 15) ? elevation + 300 - hit.distance : elevation;
            }
        }

        V3 Body(Vector3 v)
        {
            Transform t = vessel.ReferenceTransform;
            return new V3(Vector3.Dot(v, t.right), Vector3.Dot(v, -t.forward), Vector3.Dot(v, t.up));
        }

        void OnGUI()
        {
            if (Event.current.type != EventType.Repaint || !Visible) return;
            Camera cam = FlightCamera.fetch.mainCamera;
            if (cam == null) return;
            if (style == null)
            {
                style = new GUIStyle { alignment = TextAnchor.MiddleCenter, font = Font.CreateDynamicFontFromOSFont("Consolas", 20) };
                style.normal.textColor = Tint;
                mat = new Material(Shader.Find("Hidden/Internal-Colored")) { hideFlags = HideFlags.HideAndDontSave };
                mat.SetInt("_ZWrite", 0);
                mat.SetInt("_ZTest", (int)UnityEngine.Rendering.CompareFunction.Always);
                mat.SetInt("_Cull", 0);
            }

            bool inside = Inside;
            if (!inside && declutter == 3) return;
            Transform rt = vessel.ReferenceTransform;
            Vector3 pos = inside ? cam.transform.position : vessel.CoM;
            float px = Screen.height / 1080f, deg = 17 * px, cx = Screen.width * 0.5f, cy = 62 * px + 4 * deg;
            double k = 1 - Mathf.Exp(-Time.deltaTime * 6);
            alpha += (state.alphaCmd - alpha) * k;
            bank += (state.bankCmd - bank) * k;
            flare += (state.flare - flare) * k;
            double a0 = state.alphaCmd, b0 = state.bankCmd, f0 = state.flare;
            state.alphaCmd = alpha;
            state.bankCmd = bank;
            state.flare = flare;
            state.up = Body(vessel.upAxis);
            state.vel = Body(vessel.srf_velocity);
            state.g = vessel.geeForce;
            state.keas = System.Math.Sqrt(2000 * vessel.dynamicPressurekPa / 1.225) * 1.944;
            state.height = vessel.altitude - elevation - 5;
            state.declutter = declutter;
            state.runway = null;
            if (alt != null)
            {
                state.runway = new V3[4];
                for (int i = 0; i < 4; i++) state.runway[i] = Body((Vector3)(vessel.mainBody.GetWorldSurfacePosition(lat[i], lon[i], alt[i]) - (Vector3d)pos));
            }
            symbols.Build(state);
            state.alphaCmd = a0;
            state.bankCmd = b0;
            state.flare = f0;

            Vector3 r = rt.right, u = -rt.forward, f = rt.up;
            bool At(float x, float y, out Vector2 p)
            {
                if (!inside)
                {
                    p = new Vector2(cx + x * deg, cy - y * deg);
                    return true;
                }
                Vector3 w = cam.WorldToScreenPoint(pos + (r * (x * Mathf.Deg2Rad) + u * (y * Mathf.Deg2Rad) + f) * 1000);
                p = new Vector2(w.x, Screen.height - w.y);
                return w.z > 0;
            }

            mat.SetPass(0);
            GL.PushMatrix();
            GL.LoadPixelMatrix(0, Screen.width, Screen.height, 0);
            GL.Begin(GL.QUADS);
            if (!inside)
            {
                GL.Color(new Color(0, 0.05f, 0.02f, 0.3f));
                GL.Vertex3(cx - 14 * deg, cy - 4.4f * deg, 0);
                GL.Vertex3(cx + 14 * deg, cy - 4.4f * deg, 0);
                GL.Vertex3(cx + 14 * deg, cy + 18.4f * deg, 0);
                GL.Vertex3(cx - 14 * deg, cy + 18.4f * deg, 0);
            }
            GL.Color(Tint);
            foreach (Seg s in symbols.segs)
            {
                if (!At(s.x1, s.y1, out Vector2 a) || !At(s.x2, s.y2, out Vector2 b)) continue;
                Vector2 d = (b - a).normalized;
                Vector2 n = new Vector2(-d.y, d.x) * (s.w * px);
                GL.Vertex3(a.x + n.x, a.y + n.y, 0);
                GL.Vertex3(b.x + n.x, b.y + n.y, 0);
                GL.Vertex3(b.x - n.x, b.y - n.y, 0);
                GL.Vertex3(a.x - n.x, a.y - n.y, 0);
            }
            GL.End();
            GL.PopMatrix();

            if (!At(0, 0, out Vector2 c) || !At(1, 0, out Vector2 e)) return;
            style.fontSize = Mathf.Clamp(Mathf.RoundToInt((e - c).magnitude * 1.05f), 11, 60);
            foreach (Txt t in symbols.txts)
                if (At(t.x, t.y, out Vector2 q)) GUI.Label(new Rect(q.x - 100, q.y - 40, 200, 80), t.s, style);
        }

        static readonly Color Tint = new Color(0.45f, 1f, 0.5f, 0.9f);
    }
}
