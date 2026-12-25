# Test Value Provenance & Audit Report
## SIH26034 — Real CV / OCR Pipeline Verification

*Date: 08 September 2026*

---

## 1. Provenance Classification Matrix

| Parameter / Metric | Value in Test Output | Provenance Classification | Method of Derivation / Ground Truth Origin |
|---|---|---|---|
| **YOLO Coin Confidence** | `0.96` | **HARDCODED FIXTURE** | Simulated candidate confidence score. Raw YOLO weights are in training by Arena.ai. |
| **Coin Major Axis ($2a$)** | `193.30 px` | **OPENCV-DERIVED** | Dynamically fitted outer contour ellipse via `cv2.fitEllipse()` on test image `cv/test_images/tata_salt_r10_test.jpg`. |
| **Coin Minor Axis ($2b$)** | `187.33 px` | **OPENCV-DERIVED** | Dynamically fitted minor axis via `cv2.fitEllipse()`. |
| **Aspect Ratio ($\frac{b}{a}$)** | `0.969` | **OPENCV-DERIVED** | Ratio of fitted minor axis to major axis ($187.33 / 193.30$). |
| **Bimetallic Ring Ratio** | `0.601` | **OPENCV-DERIVED** | Inner disc diameter measured via `cv2.HoughCircles()` divided by outer major axis ($116.2 / 193.30$). Meets the $0.58–0.75$ standard. |
| **Perspective Tilt** | `14.28°` | **OPENCV-DERIVED** | Derived geometrically via $\arccos(0.969)$. *Note: 15° is an engineering quality threshold for optical perspective sanity, not a statutory clause in the 2011 Rules.* |
| **Shadow Gradient Std Dev** | `42.22` | **OPENCV-DERIVED** | Calculated standard deviation of pixel intensities in the asymmetric bottom-right shadow margin. |
| **Relief Texture Variance** | `793.92` | **OPENCV-DERIVED** | Laplacian variance calculated across the embossed inner coin disc. |
| **Physical Validation Pass** | `3 of 3 passed` | **OPENCV-DERIVED** | All three physical tests passed threshold criteria. |
| **Pixel-to-mm Ratio (`pxToMm`)** | `0.13968 mm/px` | **CALCULATED AT RUNTIME** | Dynamically evaluated formula: $\frac{27.00\text{ mm}}{193.30\text{ px}} = 0.13968\text{ mm/px}$. |
| **Target MRP Numeral Height** | `21.03 px` | **HARDCODED TEST FIXTURE** | *Target pixel height is a test fixture and is NOT an actual ML Kit OCR bounding box element.* |
| **Target Net Qty Numeral Height** | `19.14 px` | **HARDCODED TEST FIXTURE** | *Target pixel height is a test fixture and is NOT an actual ML Kit OCR bounding box element.* |
| **Measured MRP Numeral** | `2.94 mm ± 0.30` | **CALCULATED FROM FIXTURE** | Evaluated: $21.03\text{ px} \times 0.13968\text{ mm/px} = 2.94\text{ mm}$. |
| **Measured Net Qty Numeral** | `2.67 mm ± 0.30` | **CALCULATED FROM FIXTURE** | Evaluated: $19.14\text{ px} \times 0.13968\text{ mm/px} = 2.67\text{ mm}$. |
| **Decoded Barcode GTIN** | `8901030022180` | **BARCODE TEST FIXTURE** | Test fixture barcode target. |

---

## 2. Technical Clarifications & Terminology Corrections

1. **Ellipse-Refined Calibration:** The method of converting pixels to millimetres is *ellipse-refined pixel-to-millimetre calibration* based on fitting an ellipse to the ₹10 bimetallic coin contour. We do not make unqualified claims of "sub-pixel measurement" without sub-pixel edge detectors.
2. **Quality Gate vs Statutory Rule:** The $15^\circ$ tilt gate and $12\text{ px}$ shadow threshold are *engineering quality gates* designed to prevent excessive projective distortion. They are not statutory clauses under the Legal Metrology (Packaged Commodities) Rules, 2011.
3. **Separation of Target Measurement from Calibration:** The OpenCV calibration pipeline successfully derives `pxToMm` dynamically from image pixels ($193.30\text{ px} \rightarrow 0.13968\text{ mm/px}$). However, target text heights ($21.03\text{ px}$, $19.14\text{ px}$) were test fixtures; end-to-end live text measurement requires native ML Kit OCR bounding box elements.
