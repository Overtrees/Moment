//! 原生矢量源加载（单一规格源，与原生 NativeSplashArtwork 同源）：
//! rust/apps/ios/app/assets/native-splash/MomentSplash-{light,dark}-vector.json。
//! 字段逐值取自 JSON，不做任何再量化。

use serde_json::Value;
use std::path::PathBuf;

pub struct Gradient {
    pub start: (f64, f64),
    pub end: (f64, f64),
    pub stops: Vec<Stop>,
}

pub struct Stop {
    pub offset: f64,
    pub color: String,
    pub opacity: f64,
}

pub struct Decoration {
    pub d: String,
    pub transform: Vec<f64>,
    pub fill: String,
    pub opacity: f64,
}

pub struct SplashData {
    pub view_w: f64,
    pub view_h: f64,
    pub background: Gradient,
    pub logo_gradient: Gradient,
    pub base_path: String,
    pub decoration: Vec<Decoration>,
    pub tagline_d: String,
    pub tagline_fill: String,
    pub tagline_transform: Vec<f64>,
}

pub fn repo_root() -> PathBuf {
    if let Ok(r) = std::env::var("MN_REPO_ROOT") {
        return PathBuf::from(r);
    }
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    // rust/tools/gen-index → 仓库根 = 上三级
    manifest
        .parent()
        .and_then(|p| p.parent())
        .and_then(|p| p.parent())
        .expect("CARGO_MANIFEST_DIR 层级异常")
        .to_path_buf()
}

pub fn res_dir() -> PathBuf {
    repo_root().join("rust/apps/ios/app/assets/native-splash")
}

pub fn index_path() -> PathBuf {
    repo_root().join("rust/apps/web/index.html")
}

pub fn splash_art_path() -> PathBuf {
    repo_root().join("rust/apps/web/src/splash_art.rs")
}

fn num(v: &Value) -> f64 {
    v.as_f64().expect("矢量 JSON 数值字段缺失")
}

fn pair(v: &Value) -> (f64, f64) {
    let a = v.as_array().expect("坐标对应为数组");
    (num(&a[0]), num(&a[1]))
}

fn gradient(v: &Value) -> Gradient {
    let stops = v["stops"]
        .as_array()
        .expect("stops 应为数组")
        .iter()
        .map(|s| Stop {
            offset: num(&s["offset"]),
            color: s["color"].as_str().expect("stop color").to_string(),
            opacity: s.get("opacity").map(num).unwrap_or(1.0),
        })
        .collect();
    Gradient {
        start: pair(&v["start"]),
        end: pair(&v["end"]),
        stops,
    }
}

fn num_vec(v: &Value) -> Vec<f64> {
    v.as_array()
        .expect("应为数值数组")
        .iter()
        .map(num)
        .collect()
}

pub fn load(mode: &str) -> SplashData {
    let path = res_dir().join(format!("MomentSplash-{mode}-vector.json"));
    let text = std::fs::read_to_string(&path)
        .unwrap_or_else(|e| panic!("读矢量源 {} 失败: {e}", path.display()));
    let v: Value = serde_json::from_str(&text).expect("矢量 JSON 解析失败");
    SplashData {
        view_w: num(&v["viewBox"]["width"]),
        view_h: num(&v["viewBox"]["height"]),
        background: gradient(&v["background"]),
        logo_gradient: gradient(&v["logo"]["gradient"]),
        base_path: v["logo"]["basePath"]
            .as_str()
            .expect("basePath")
            .to_string(),
        decoration: v["logo"]["decoration"]
            .as_array()
            .expect("decoration 应为数组")
            .iter()
            .map(|d| Decoration {
                d: d["d"].as_str().expect("deco d").to_string(),
                transform: num_vec(&d["transform"]),
                fill: d["fill"].as_str().expect("deco fill").to_string(),
                opacity: num(&d["opacity"]),
            })
            .collect(),
        tagline_d: v["tagline"]["d"].as_str().expect("tagline d").to_string(),
        tagline_fill: v["tagline"]["fill"]
            .as_str()
            .unwrap_or("")
            .to_string(),
        tagline_transform: num_vec(&v["tagline"]["transform"]),
    }
}
