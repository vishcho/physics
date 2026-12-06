# 物理試卷整理

以每份試卷為單位，從帶有學生筆跡的原始掃描，整理出空白題目與題目附詳解兩個版本。兩個版本共用同一份題目來源。

## 目錄

```text
physics/
├─ README.md
├─ .gitignore
├─ build.ps1
├─ shared/
│  └─ preamble.tex                 # 共用套件、字型、排版與詳解開關
└─ exams/
   └─ bdsh-114-2-2/
      ├─ raw/                      # 原始掃描，保留學生筆跡
      │  └─ page-01.jpg … page-04.jpg
      ├─ src/
      │  ├─ questions.tex          # 題幹、選項、題組與現有 TikZ 圖
      │  ├─ solutions.tex          # 依題號填寫答案與詳解
      │  └─ figures/               # 裁切、清理或重繪後的插圖
      ├─ blank/
      │  ├─ main.tex               # 空白卷入口
      │  └─ bdsh-114-2-2-blank.pdf
      ├─ ans/
      │  ├─ main.tex               # 詳解卷入口
      │  └─ bdsh-114-2-2-ans.pdf
      └─ build/                    # 各版本編譯暫存，不納入 Git
         ├─ blank/
         └─ ans/
```

## 編譯

需要 XeLaTeX（MiKTeX、TeX Live 或 TinyTeX）、`Noto Serif TC` 字型，以及 `geometry`、`xeCJK`、`amsmath`、`tikz`、`enumitem` 套件。

在專案根目錄執行：

```powershell
# 同時產生空白卷與詳解卷。
.\build.ps1 -Exam bdsh-114-2-2

# 只編譯指定版本。
.\build.ps1 -Exam bdsh-114-2-2 -Version blank
.\build.ps1 -Exam bdsh-114-2-2 -Version ans
```

若本機 PowerShell 執行原則擋住腳本，可只對這次執行使用：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Exam bdsh-114-2-2
```

腳本會先尋找 PATH 與常見安裝位置的 XeLaTeX，並從各版 `main.tex` 所在目錄編譯兩次。中間產物放入 `build/blank/` 或 `build/ans/`，成功後才將 PDF 複製到對應的 `blank/` 或 `ans/`。編譯失敗時回傳非零狀態，該版原有的 PDF 會保留；查閱 `build/<版本>/<試卷代號>-<版本>.log` 可追蹤錯誤。

若從其他目錄操作，使用 `build.ps1` 的完整路徑即可。若直接執行 XeLaTeX，請先切換至對應的 `blank/` 或 `ans/` 目錄，以維持相對路徑正確。

## 修改題目與詳解

- 題幹、選項、題組及共用圖形只修改 `src/questions.tex`。
- 答案與詳解只修改 `src/solutions.tex`。空白卷不載入這個檔案。
- `shared/preamble.tex` 管理所有試卷共用的字型、版面與自訂指令；各份試卷自己的設定可放在其入口檔，避免影響其他試卷。
- 原始掃描只放在 `raw/`；整理過的圖放在 `src/figures/`。現有 TikZ 圖仍留在題目中，有重用需求時再抽成獨立檔案。

詳解使用題號對應：

```tex
\DeclareSolution{1}{
  在此填寫核對後的答案與推導，可使用數學式、段落與圖形。
}
\DeclareSolution{18.1}{
  子題使用完整編號。
}
```

在題目中，`\ShowSolution{1}` 只會於詳解版顯示第 1 題的詳解；`\AnswerSpace{18.1}{8mm}` 會於空白卷保留 8 mm 的作答空間，於詳解版改為顯示第 18.1 題的詳解。新增或調整題號時，兩個檔案的題號須保持一致。

`bdsh-114-2-2` 已補齊第 1～17 題與第 18～20 題各子題，共 25 則簡易詳解，包含答案、關鍵公式與計算。題意涉及路徑、軌道、磁鐵固定條件或彈簧總長的解讀，已在對應詳解中註明。

## 新增試卷

1. 在 `exams/` 下建立新試卷目錄，沿用 `raw/`、`src/figures/`、`blank/`、`ans/` 結構。
2. 複製現有兩個 `main.tex` 作為入口；在 `src/` 建立新試卷的 `questions.tex` 與 `solutions.tex`。
3. 將掃描圖片按頁序命名為 `page-01.jpg`、`page-02.jpg` 等；填入題目、詳解及對應的顯示位置。
4. 執行 `.\build.ps1 -Exam 新試卷代號`。`build/` 與兩個版本的 PDF 會自動產生，不需複製舊試卷的編譯產物。

現有代號 `bdsh-114-2-2` 表示學校代號、民國學年度、學期、段考次序。代號使用英數字、連字號或底線；若同校同次段考會收錄不同年級，可加入 `g11` 等年級識別，避免重名。

## 版本控制與編碼

原始掃描、LaTeX 來源與兩個版本的正式 PDF 可納入 Git。`build/`、`.aux`、`.log`、`.synctex.gz` 等中間產物由 `.gitignore` 排除。

所有文字檔使用 UTF-8。使用 PowerShell 讀寫文字檔時，請明確指定 `-Encoding utf8`。
