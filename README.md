# HW4：光柵化與著色

## 完成項目

- [x] 重心座標與透視校正插值
- [x] Phong shading
- [x] Flat shading
- [x] Gouraud shading

## 程式流程概述

每個 Material 會將三角形頂點資料與矩陣傳給 Vertex Shader。Vertex Shader 回傳的第一組資料是 `gl_Position`，供 `GameObject.Draw()` 決定三角形畫在畫面上的位置；後續資料則是 varying，例如世界座標、法線或顏色。`GameObject.Draw()` 逐一檢查三角形覆蓋的像素，對每個像素計算插值資料，再交給 Material 呼叫 Fragment Shader 產生顏色。

## 重心座標與透視校正

在 [`util.pde`](HW4/util.pde) 的 [`barycentric(P, verts)`](HW4/util.pde) 中，程式先將三個 clip-space 頂點除以各自的 `w`，取得投影後的位置。接著以 2D 叉積計算三角形面積比例，得到一般重心權重 `a`、`b`、`g`。

由於透視投影會讓一般線性插值產生偏差，程式再將各權重除以對應頂點的 clip-space `w`，並重新正規化：

```text
a' = a / wA,  b' = b / wB,  g' = g / wC
alpha = a' / (a' + b' + g')
beta  = b' / (a' + b' + g')
gamma = g' / (a' + b' + g')
```

[`GameObject.Draw()`](HW4/GameObject.pde) 使用這些校正後的權重呼叫 [`interpolation()`](HW4/util.pde)，插值 Vertex Shader 回傳的 varying。若三個頂點接近共線，`barycentric()` 會使用平均權重，避免除以接近零的面積。

## Phong Shading

[`PhongVertexShader`](HW4/ColorShader.pde) 輸出三角形頂點的 clip-space 位置、世界座標位置和世界座標法線。[`PhongMaterial`](HW4/Material.pde) 將這些資料以及 albedo、`Kd`、`Ks`、高光指數 `m` 傳給 [`PhongFragmentShader`](HW4/ColorShader.pde)。Rasterizer 先對位置與法線做透視校正插值，因此 Fragment Shader 能在每個像素取得該處的世界座標和法線。

Fragment Shader 將法線正規化，計算指向光源的單位向量 `L` 和指向相機的單位向量 `V`，再組合三項光照：

- **Ambient**：環境光，不依賴表面法線。
- **Diffuse**：使用 `max(0, N · L)` 計算表面朝向光源的程度，並乘上材質 albedo。
- **Specular**：由法線與光線計算反射方向 `R`，再使用 `max(0, R · V)^m` 計算高光，並乘上 `Ks`。

最後將環境光、漫反射和鏡面反射相加，作為該像素的顏色。因為每個像素都重新計算光照，Phong 能呈現細緻的高光變化。

## Flat Shading

Flat 和 Phong 使用相同概念的光照計算，差異在法線。[`FlatVertexShader`](HW4/ColorShader.pde) 先將三個頂點轉成世界座標，再以兩條三角形邊的叉積計算法線：

```text
N = normalize((P1 - P0) × (P2 - P0))
```

這個面法線會複製給三個頂點，讓整個三角形插值後仍使用同一個法線。[`FlatFragmentShader`](HW4/ColorShader.pde) 再以該法線及每個像素自己的世界座標計算光照。因此 Flat 的法線在面內不變，但點光源方向會隨像素位置改變，面上的明暗不一定完全一致。

## Gouraud Shading

Gouraud 將光照計算從 Fragment Shader 移到 [`GouraudVertexShader`](HW4/ColorShader.pde)。Vertex Shader 對三個頂點分別取得世界座標與法線，計算 `L`、`V` 以及 Ambient、Diffuse、Specular，得到三個頂點顏色。

Vertex Shader 回傳 `{ gl_Position, vertexColor }`。在 [`GameObject.Draw()`](HW4/GameObject.pde) 中，`gl_Position` 用來光柵化三角形；第二組資料 `vertexColor` 則會依透視校正後的重心權重插值。[`GouraudMaterial`](HW4/Material.pde) 把插值後的顏色傳給 [`GouraudFragmentShader`](HW4/ColorShader.pde)，後者直接輸出該顏色，不再重新計算光照。

## 三種著色方式比較

| 方法 | 光照計算位置 | 插值的主要資料 | 視覺特性 |
| --- | --- | --- | --- |
| Flat | 每個像素 | 同一個面法線 | 每個三角形使用固定法線，面與面之間較有稜角感 |
| Phong | 每個像素 | 頂點法線 | 法線平滑變化，高光細節較完整 |
| Gouraud | 每個頂點 | 頂點算出的顏色 | 計算量較低，但小而集中的高光可能在頂點之間消失 |

## 執行結果

### Phong Shading

![Phong shading 執行結果](HW4/img/Phong.png)

### Flat Shading

![Flat shading 執行結果](HW4/img/Flat.png)

### Gouraud Shading

![Gouraud shading 執行結果](HW4/img/Gouraud.png)

## AI 使用說明

我使用 ChatGPT 詢問重心座標、透視校正、座標空間，以及 Phong、Flat、Gouraud 三種著色流程的差異。實作過程中，也用它協助追蹤 Material、Vertex Shader、Rasterizer 和 Fragment Shader 之間的資料傳遞，並釐清 Vector3、Vector4 與 varying 的用途。我依照理解逐步修改程式，並自行執行專案、檢查畫面與整理截圖。
