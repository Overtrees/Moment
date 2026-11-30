//! 图片页缩放查看状态机（feat_web_image_page_zoom，
//! 2026-11-30；用户 2026-11-26 裁定破例加入手动缩放、
//! 2026-11-30 明确适用范围含 Web）：纯逻辑、无 DOM——
//! 几何、手势会话、倍率/平移钳制全收此一处，ImagePage
//! 只做事件接线与 transform 呈现（与原生 Zoomable-
//! ImageView 的 UIScrollView 口径逐项对齐）：
//! · 默认呈现不变量：相对倍率 z=1 即 contain 适配态
//!   （base = min(视口宽/图宽, 视口高/图高, 1)，大图
//!   只缩、小图不放大、区内居中——由 panels.css 的
//!   .img-page-img 既有规则承载，本机不重算呈现，只
//!   在其上叠 transform）；
//! · 缩放只在用户手动时触发：双击在 z=1 ↔ 2.5 间切换
//!   （向点缩放）、双指捏合连续缩放（上限 = 原生绝对
//!   上限 max(base×4, 1) 的相对形 max(4, 1/base)）、
//!   缩放后单指拖移查看；
//! · 平移钳制：缩放后图在某轴不大于视口时该轴恒居中
//!   （t=0），大于视口时 |t| ≤ (图长−视口长)/2，不露
//!   白边、不飞出；
//! · 复位路径：再双击回 z=1、换图（自然尺寸变化）、
//!   视口尺寸变化（旋转/分栏，与原生 fit 的 resized
//!   复位同口径）、离开页面（组件卸载自清）。
//! 坐标口径：输入点皆为视口坐标（相对内容区内容盒
//! 左上），锚点数学以视口中心为原点——呈现侧 img 经
//! flex 居中、transform-origin 为自身中心，二者恒同
//! 点（内容区无滚动、图恒居中于内容盒）。
//! 手势整串口径：点按判定（双击识别）收在本机内由
//! pointerdown/up 的时刻与位移判定，不依赖浏览器
//! dblclick 合成（触摸路径各浏览器合成口径不一）；
//! 呈现侧以 touch-action:none 掐断浏览器自身的捏合
//! 缩放/滚动与兼容回声，pointer 事件是唯一入口。

/// 双击放大的目标相对倍率（原生双击 target =
/// base×2.5 的相对形）。
pub const DOUBLE_TAP_ZOOM: f64 = 2.5;
/// 捏合相对倍率上限基数（原生绝对上限 base×4 的
/// 相对形；base<0.25 的超大图由 1/base 保底支兜住
/// 1:1 像素级查看，与原生 max(base×4, 1) 逐值等价）。
pub const MAX_ZOOM_FACTOR: f64 = 4.0;
/// 点按判定的位移上限（px）与时长上限（ms）：超
/// 出任一即非点按（是拖移或长按）。
const TAP_MAX_MOVE: f64 = 10.0;
const TAP_MAX_MS: f64 = 400.0;
/// 双击判定的两点按时间窗（ms）与落点距离上限。
const DOUBLE_TAP_WINDOW_MS: f64 = 350.0;
const DOUBLE_TAP_MAX_DIST: f64 = 48.0;

/// 手势事件对手势机的回效（呈现侧据此加过渡动画
/// 与 Diag 打点；连续缩放/平移回 None）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Fx {
    None,
    /// 双击放大落定。
    ZoomIn,
    /// 双击复位落定。
    Reset,
}

/// 单指会话（按下点、当前点、按下时刻、是否已
/// 构成拖移、是否捏合残留指——残留指抬起不作点按）。
#[derive(Debug, Clone, Copy)]
struct Pointer {
    id: i32,
    down_x: f64,
    down_y: f64,
    x: f64,
    y: f64,
    down_ms: f64,
    dragged: bool,
    post_pinch: bool,
}

/// 捏合会话起点（双指起始距离/中点与当时的倍率/
/// 平移——移动时以起点为锚整段映射，不逐帧累积
/// 误差）。
#[derive(Debug, Clone, Copy)]
struct Pinch {
    dist0: f64,
    mid_x: f64,
    mid_y: f64,
    z0: f64,
    tx0: f64,
    ty0: f64,
}

/// 图片页缩放状态机（单点）。几何未就绪（视口或
/// 自然尺寸为 0）时一切手势为空转、transform 为
/// 恒等——默认呈现完全由 CSS 承载。
#[derive(Debug, Clone)]
pub struct ImgZoom {
    vw: f64,
    vh: f64,
    nat_w: f64,
    nat_h: f64,
    z: f64,
    tx: f64,
    ty: f64,
    pointers: [Option<Pointer>; 2],
    pinch: Option<Pinch>,
    last_tap: Option<(f64, f64, f64)>,
}

impl Default for ImgZoom {
    fn default() -> Self {
        Self::new()
    }
}

impl ImgZoom {
    pub fn new() -> Self {
        ImgZoom {
            vw: 0.0,
            vh: 0.0,
            nat_w: 0.0,
            nat_h: 0.0,
            z: 1.0,
            tx: 0.0,
            ty: 0.0,
            pointers: [None, None],
            pinch: None,
            last_tap: None,
        }
    }

    /// 几何喂入（视口 px + 自然尺寸 px）：自然尺寸
    /// 变化（换图）或视口尺寸变化（旋转/分栏）即整
    /// 段复位（与原生 fit 的 resized/换图复位同口
    /// 径）；同值重喂为空转（量测通道的重复回读不
    /// 打扰用户缩放态）。
    pub fn set_geometry(&mut self, vw: f64, vh: f64, nat_w: f64, nat_h: f64) {
        if vw == self.vw && vh == self.vh && nat_w == self.nat_w && nat_h == self.nat_h {
            return;
        }
        self.vw = vw;
        self.vh = vh;
        self.nat_w = nat_w;
        self.nat_h = nat_h;
        self.reset();
    }

    /// 仅视口原点等无关量变化时不调用本机；视口尺
    /// 寸变化走 set_geometry（复位口径见上）。
    pub fn geometry_ready(&self) -> bool {
        self.vw > 0.0 && self.vh > 0.0 && self.nat_w > 0.0 && self.nat_h > 0.0
    }

    /// 适配倍率（原生 base）：min(视口/图, 1)——大
    /// 图只缩、小图不放大。
    pub fn base(&self) -> f64 {
        if !self.geometry_ready() {
            return 1.0;
        }
        (self.vw / self.nat_w).min(self.vh / self.nat_h).min(1.0)
    }

    /// 相对倍率上限：max(4, 1/base)（原生绝对上限
    /// max(base×4, 1) 的相对形，逐值等价）。
    pub fn z_max(&self) -> f64 {
        MAX_ZOOM_FACTOR.max(1.0 / self.base())
    }

    pub fn z(&self) -> f64 {
        self.z
    }

    pub fn is_zoomed(&self) -> bool {
        self.z > 1.001
    }

    /// 整段复位（z=1、平移归零、手势会话清空）。
    pub fn reset(&mut self) {
        self.z = 1.0;
        self.tx = 0.0;
        self.ty = 0.0;
        self.pointers = [None, None];
        self.pinch = None;
        self.last_tap = None;
    }

    /// 呈现 transform（img 的 CSS transform 值，
    /// transform-origin 由样式表定为 center）：适
    /// 配态恒为 "none"（默认呈现与未缩放口径逐字
    /// 不变）。
    pub fn transform(&self) -> String {
        if !self.is_zoomed() && self.tx == 0.0 && self.ty == 0.0 {
            return "none".to_string();
        }
        format!(
            "translate({:.2}px, {:.2}px) scale({:.4})",
            self.tx, self.ty, self.z
        )
    }

    /// 以视口点 (ax, ay) 为锚设倍率：锚点下的图内
    /// 容在缩放前后停留在同一视口位置（原生 zoom
    /// to point 的等价式）。锚点数学：内容偏移 c
    /// （相对视口中心）满足 a−c中心 = c*z + t。
    fn set_zoom_anchored(&mut self, z_new: f64, ax: f64, ay: f64) {
        let z_new = z_new.clamp(1.0, self.z_max());
        let cx = self.vw / 2.0;
        let cy = self.vh / 2.0;
        let (px, py) = (ax - cx, ay - cy);
        let (ox, oy) = ((px - self.tx) / self.z, (py - self.ty) / self.z);
        self.z = z_new;
        self.tx = px - ox * z_new;
        self.ty = py - oy * z_new;
        self.clamp_translation();
    }

    /// 平移钳制（与原生 contentInset 居中 + 偏移钳
    /// 制等价）：缩放后图某轴不大于视口 → 该轴居
    /// 中（t=0）；大于视口 → |t| ≤ (图长−视口)/2。
    fn clamp_translation(&mut self) {
        let base = self.base();
        let dw = self.nat_w * base * self.z;
        let dh = self.nat_h * base * self.z;
        self.tx = if dw <= self.vw {
            0.0
        } else {
            self.tx.clamp(-(dw - self.vw) / 2.0, (dw - self.vw) / 2.0)
        };
        self.ty = if dh <= self.vh {
            0.0
        } else {
            self.ty.clamp(-(dh - self.vh) / 2.0, (dh - self.vh) / 2.0)
        };
    }

    /// 双击切换（呈现侧的点按判定命中后调用，亦
    /// 为状态机内部点按链的落点）：已缩放 → 复
    /// 位；适配态 → 向点放大至 2.5（钳上限）。
    pub fn double_tap(&mut self, x: f64, y: f64) -> Fx {
        if !self.geometry_ready() {
            return Fx::None;
        }
        if self.is_zoomed() {
            self.z = 1.0;
            self.tx = 0.0;
            self.ty = 0.0;
            Fx::Reset
        } else {
            let target = DOUBLE_TAP_ZOOM.min(self.z_max());
            self.set_zoom_anchored(target, x, y);
            Fx::ZoomIn
        }
    }

    fn pointer_slot(&self, id: i32) -> Option<usize> {
        self.pointers.iter().position(|p| p.map(|q| q.id) == Some(id))
    }

    fn active_count(&self) -> usize {
        self.pointers.iter().filter(|p| p.is_some()).count()
    }

    /// 指按下：第一指起单指会话；第二指起捏合会
    /// 话（记录起点锚，未决点按作废）；会话已满
    /// 时整段重开（漏收抬起事件的自愈）。
    pub fn pointer_down(&mut self, id: i32, x: f64, y: f64, now_ms: f64) {
        if self.pointer_slot(id).is_some() {
            return;
        }
        if self.active_count() >= 2 {
            self.pointers = [None, None];
            self.pinch = None;
        }
        let slot = if self.pointers[0].is_none() { 0 } else { 1 };
        self.pointers[slot] = Some(Pointer {
            id,
            down_x: x,
            down_y: y,
            x,
            y,
            down_ms: now_ms,
            dragged: false,
            post_pinch: false,
        });
        if self.active_count() == 2 {
            self.last_tap = None;
            let [a, b] = self.pointers.map(|p| p.unwrap());
            self.pinch = Some(Pinch {
                dist0: dist(a.x, a.y, b.x, b.y),
                mid_x: (a.x + b.x) / 2.0,
                mid_y: (a.y + b.y) / 2.0,
                z0: self.z,
                tx0: self.tx,
                ty0: self.ty,
            });
        }
    }

    /// 指移动：捏合中按起点锚整段映射倍率与中点
    /// 锚平移；单指且已缩放时拖移（位移超点按阈
    /// 值即标记 dragged、点按资格取消）。
    pub fn pointer_move(&mut self, id: i32, x: f64, y: f64) {
        let Some(slot) = self.pointer_slot(id) else {
            return;
        };
        let prev = self.pointers[slot].unwrap();
        let dx = x - prev.x;
        let dy = y - prev.y;
        let mut p = prev;
        p.x = x;
        p.y = y;
        if (x - p.down_x).abs() > TAP_MAX_MOVE || (y - p.down_y).abs() > TAP_MAX_MOVE {
            p.dragged = true;
        }
        self.pointers[slot] = Some(p);
        if let Some(pin) = self.pinch {
            let [a, b] = self.pointers.map(|q| q.unwrap());
            let d = dist(a.x, a.y, b.x, b.y);
            if pin.dist0 > 0.0 {
                // 先按起始中点锚设倍率，再叠中点位移。
                self.z = pin.z0;
                self.tx = pin.tx0;
                self.ty = pin.ty0;
                let z_new = (pin.z0 * d / pin.dist0).clamp(1.0, self.z_max());
                self.set_zoom_anchored(z_new, pin.mid_x, pin.mid_y);
                let mx = (a.x + b.x) / 2.0;
                let my = (a.y + b.y) / 2.0;
                self.tx += mx - pin.mid_x;
                self.ty += my - pin.mid_y;
                self.clamp_translation();
            }
        } else if self.active_count() == 1 && self.is_zoomed() && p.dragged {
            // 首次越阈这一帧从按下点起算（无死区，
            // 与原生 UIScrollView 自 0 起平移同感）。
            let (mx, my) = if prev.dragged {
                (dx, dy)
            } else {
                (x - p.down_x, y - p.down_y)
            };
            self.tx += mx;
            self.ty += my;
            self.clamp_translation();
        }
    }

    /// 指抬起：捏合结束时残留指转平移锚（不作点
    /// 按）；单指点按（短时、小位移、非拖移、非
    /// 捏合残留）进双击判定——窗内二击即切换缩
    /// 放，否则记为待决点按。
    pub fn pointer_up(&mut self, id: i32, x: f64, y: f64, now_ms: f64) -> Fx {
        let Some(slot) = self.pointer_slot(id) else {
            return Fx::None;
        };
        let p = self.pointers[slot].unwrap();
        self.pointers[slot] = None;
        if self.pinch.take().is_some() {
            // 捏合收尾：残留指（若有）重置锚点并标
            // 记 post_pinch，其抬起不作点按。
            for q in self.pointers.iter_mut().flatten() {
                q.down_x = q.x;
                q.down_y = q.y;
                q.down_ms = now_ms;
                q.dragged = false;
                q.post_pinch = true;
            }
            return Fx::None;
        }
        let is_tap = !p.dragged
            && !p.post_pinch
            && now_ms - p.down_ms <= TAP_MAX_MS
            && (x - p.down_x).abs() <= TAP_MAX_MOVE
            && (y - p.down_y).abs() <= TAP_MAX_MOVE;
        if !is_tap {
            return Fx::None;
        }
        if let Some((lx, ly, lms)) = self.last_tap {
            if now_ms - lms <= DOUBLE_TAP_WINDOW_MS && dist(x, y, lx, ly) <= DOUBLE_TAP_MAX_DIST {
                self.last_tap = None;
                return self.double_tap(x, y);
            }
        }
        self.last_tap = Some((x, y, now_ms));
        Fx::None
    }

    /// 指取消（系统打断）：与抬起同路收尾，但永
    /// 不作点按。
    pub fn pointer_cancel(&mut self, id: i32) {
        if let Some(slot) = self.pointer_slot(id) {
            self.pointers[slot] = None;
        }
        if self.active_count() < 2 {
            self.pinch = None;
            for q in self.pointers.iter_mut().flatten() {
                q.down_x = q.x;
                q.down_y = q.y;
                q.dragged = false;
                q.post_pinch = true;
            }
        }
        self.last_tap = None;
    }
}

fn dist(x1: f64, y1: f64, x2: f64, y2: f64) -> f64 {
    ((x2 - x1).powi(2) + (y2 - y1).powi(2)).sqrt()
}

/// 量测通道消息（ImagePage 的 eval JS 与本机之
/// 间的自产固定协议）：{"t":"geo","nat":[w,h],
/// "vw":..,"vh":..,"ox":..,"oy":..} / {"t":"view",
/// ...} / {"t":"error"} / {"t":"none"}。以定形提
/// 取解析（键定位 + 数值 token 读），不引通用
/// JSON 解析——协议自产自销、形状恒定，解析失
/// 败回 None 由调用方跳过（与通道异常同路）。
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct GeoMsg {
    pub kind: GeoKind,
    pub vw: f64,
    pub vh: f64,
    pub ox: f64,
    pub oy: f64,
    pub nat: Option<(f64, f64)>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum GeoKind {
    Geo,
    View,
    Error,
    NoImg,
    Other,
}

fn num_after(msg: &str, key: &str) -> Option<f64> {
    let at = msg.find(key)? + key.len();
    let tok: String = msg[at..]
        .chars()
        .take_while(|c| c.is_ascii_digit() || matches!(c, '.' | '-' | '+' | 'e' | 'E'))
        .collect();
    tok.parse().ok()
}

pub fn parse_geo_msg(msg: &str) -> Option<GeoMsg> {
    let at = msg.find("\"t\":\"")? + 5;
    let end = msg[at..].find('"')? + at;
    let kind = match &msg[at..end] {
        "geo" => GeoKind::Geo,
        "view" => GeoKind::View,
        "error" => GeoKind::Error,
        "none" => GeoKind::NoImg,
        _ => GeoKind::Other,
    };
    let nat = (|| {
        let at = msg.find("\"nat\":[")? + 7;
        let rest = &msg[at..];
        let comma = rest.find(',')?;
        let w: f64 = rest[..comma].trim().parse().ok()?;
        let hend = rest[comma + 1..].find(']')? + comma + 1;
        let h: f64 = rest[comma + 1..hend].trim().parse().ok()?;
        Some((w, h))
    })();
    Some(GeoMsg {
        kind,
        vw: num_after(msg, "\"vw\":").unwrap_or(0.0),
        vh: num_after(msg, "\"vh\":").unwrap_or(0.0),
        ox: num_after(msg, "\"ox\":").unwrap_or(0.0),
        oy: num_after(msg, "\"oy\":").unwrap_or(0.0),
        nat,
    })
}

/// GIF 判读（Diag 打点与断言用；呈现恒走原图
/// <img> 直呈、浏览器原生播放动图，本判定不参
/// 与呈现分支）：文件名或 URL 以 .gif 结尾（剥
/// 查询串、大小写不敏感），或 data:image/gif。
pub fn is_gif(name: &str, src: &str) -> bool {
    fn ends_gif(s: &str) -> bool {
        let path = s.split(['?', '#']).next().unwrap_or("");
        path.to_ascii_lowercase().ends_with(".gif")
    }
    ends_gif(name) || ends_gif(src) || src.starts_with("data:image/gif")
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 视口 400×800、图 1600×1200：base = min(
    /// 0.25, 0.667, 1) = 0.25。
    fn zoomed_machine() -> ImgZoom {
        let mut m = ImgZoom::new();
        m.set_geometry(400.0, 800.0, 1600.0, 1200.0);
        m
    }

    #[test]
    fn base_fit_rules() {
        let m = zoomed_machine();
        assert_eq!(m.base(), 0.25);
        // 小图不放大：base 钳 1。
        let mut s = ImgZoom::new();
        s.set_geometry(400.0, 800.0, 200.0, 100.0);
        assert_eq!(s.base(), 1.0);
        // 上限：常规图相对 4；超大图（base<0.25）
        // 由 1/base 保底（1:1 可达）。
        assert_eq!(m.z_max(), 4.0);
        let mut big = ImgZoom::new();
        big.set_geometry(400.0, 800.0, 4000.0, 4000.0);
        assert_eq!(big.base(), 0.1);
        assert_eq!(big.z_max(), 10.0);
    }

    #[test]
    fn default_transform_is_none() {
        let m = zoomed_machine();
        assert_eq!(m.transform(), "none");
        assert!(!m.is_zoomed());
    }

    #[test]
    fn double_tap_toggles_and_anchors() {
        let mut m = zoomed_machine();
        // 视口中心双击：锚点即原点，平移恒 0。
        assert_eq!(m.double_tap(200.0, 400.0), Fx::ZoomIn);
        assert_eq!(m.z(), 2.5);
        assert_eq!((m.tx, m.ty), (0.0, 0.0));
        // 再双击复位。
        assert_eq!(m.double_tap(200.0, 400.0), Fx::Reset);
        assert_eq!(m.transform(), "none");
    }

    #[test]
    fn double_tap_off_center_keeps_point() {
        let mut m = zoomed_machine();
        // 点 (300, 400)：相对中心偏移 (100, 0)；
        // z 1→2.5 后该点内容应仍在原位：
        // t = p − p/z * z_new = 100 − 100*2.5 = −150，
        // 但 disp 宽 = 1600*.25*2.5 = 1000 > 400，
        // 钳界 (1000−400)/2 = 300，−150 在界内。
        m.double_tap(300.0, 400.0);
        assert_eq!(m.tx, -150.0);
        assert_eq!(m.ty, 0.0);
    }

    #[test]
    fn pan_clamps_to_edges() {
        let mut m = zoomed_machine();
        m.double_tap(200.0, 400.0); // z=2.5, disp=1000×750
        m.pointer_down(1, 200.0, 400.0, 0.0);
        m.pointer_move(1, -2000.0, 400.0);
        m.pointer_up(1, -2000.0, 400.0, 100.0);
        // 横向钳 (1000−400)/2 = 300；纵向图高 750
        // < 视口 800 → 恒居中 0。
        assert_eq!(m.tx, -300.0);
        assert_eq!(m.ty, 0.0);
    }

    #[test]
    fn pinch_scales_and_clamps() {
        let mut m = zoomed_machine();
        m.pointer_down(1, 150.0, 400.0, 0.0);
        m.pointer_down(2, 250.0, 400.0, 0.0);
        // 距离 100 → 300：z = 3.0。
        m.pointer_move(2, 450.0, 400.0);
        assert!((m.z() - 3.0).abs() < 1e-9, "z={}", m.z());
        // 距离拉到 1000：z 钳 z_max=4。
        m.pointer_move(2, 1250.0, 400.0);
        assert_eq!(m.z(), 4.0);
        // 距离缩回 50：z 钳下限 1（不小于适配态）。
        m.pointer_move(2, 200.0, 400.0);
        assert_eq!(m.z(), 1.0);
        m.pointer_up(2, 200.0, 400.0, 50.0);
        m.pointer_up(1, 150.0, 400.0, 60.0);
        // 捏合残留指抬起不触发点按/双击。
        assert_eq!(m.transform(), "none");
    }

    #[test]
    fn tap_chain_double_tap_via_pointers() {
        let mut m = zoomed_machine();
        let tap = |m: &mut ImgZoom, ms: f64| {
            m.pointer_down(1, 200.0, 400.0, ms);
            m.pointer_up(1, 200.0, 400.0, ms + 80.0)
        };
        assert_eq!(tap(&mut m, 0.0), Fx::None);
        assert_eq!(tap(&mut m, 200.0), Fx::ZoomIn);
        assert!(m.is_zoomed());
        // 窗外单点按不切换（只记待决点按）。
        assert_eq!(tap(&mut m, 2000.0), Fx::None);
        assert!(m.is_zoomed());
        // 与待决点按成双击（间隔 300ms 在窗内）
        // → 复位。
        assert_eq!(tap(&mut m, 2300.0), Fx::Reset);
        assert!(!m.is_zoomed());
    }

    #[test]
    fn drag_is_not_a_tap() {
        let mut m = zoomed_machine();
        m.pointer_down(1, 200.0, 400.0, 0.0);
        m.pointer_move(1, 260.0, 400.0);
        assert_eq!(m.pointer_up(1, 260.0, 400.0, 100.0), Fx::None);
        // 适配态拖移不产平移（z=1 无可移）。
        assert_eq!(m.transform(), "none");
    }

    #[test]
    fn geometry_change_resets() {
        let mut m = zoomed_machine();
        m.double_tap(200.0, 400.0);
        assert!(m.is_zoomed());
        // 同值重喂不打扰。
        m.set_geometry(400.0, 800.0, 1600.0, 1200.0);
        assert!(m.is_zoomed());
        // 换图复位。
        m.set_geometry(400.0, 800.0, 800.0, 800.0);
        assert!(!m.is_zoomed());
        // 视口变化复位。
        m.double_tap(200.0, 400.0);
        m.set_geometry(800.0, 400.0, 800.0, 800.0);
        assert!(!m.is_zoomed());
    }

    #[test]
    fn geo_msg_parse() {
        let g = parse_geo_msg(
            "{\"t\":\"geo\",\"nat\":[3024,4032],\"vw\":390,\"vh\":700,\"ox\":0,\"oy\":126}",
        )
        .unwrap();
        assert_eq!(g.kind, GeoKind::Geo);
        assert_eq!(g.nat, Some((3024.0, 4032.0)));
        assert_eq!((g.vw, g.vh, g.ox, g.oy), (390.0, 700.0, 0.0, 126.0));
        let v = parse_geo_msg(
            "{\"t\":\"view\",\"vw\":700.5,\"vh\":390,\"ox\":12,\"oy\":0}",
        )
        .unwrap();
        assert_eq!(v.kind, GeoKind::View);
        assert_eq!(v.nat, None);
        assert_eq!(v.vw, 700.5);
        assert_eq!(
            parse_geo_msg("{\"t\":\"error\"}").unwrap().kind,
            GeoKind::Error
        );
        assert_eq!(
            parse_geo_msg("{\"t\":\"none\"}").unwrap().kind,
            GeoKind::NoImg
        );
        assert!(parse_geo_msg("not json").is_none());
        assert!(parse_geo_msg("{}").is_none());
    }

    #[test]
    fn gif_detection() {
        assert!(is_gif("动图.GIF", ""));
        assert!(is_gif("", "https://x/a.gif?size=1"));
        assert!(is_gif("", "data:image/gif;base64,R0l"));
        assert!(!is_gif("a.png", "blob:https://x/9f2"));
        assert!(!is_gif("gift.png", ""));
    }
}
