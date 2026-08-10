---
name: office-doc
description: "Use this skill whenever the user wants to read the content of a legacy Word .doc file (Word 97-2003 binary format) and get it as Markdown. Triggers include: any mention of '.doc', 'doc cũ', 'Word 97-2003', 'văn bản định dạng cũ', 'file .doc không mở được', or requests to extract/read/tóm tắt content from a .doc file. Reads natively via Word COM (Word.Application -> Documents.Open) — no conversion, source file is never modified. Do NOT use for .docx/.dotx (use office-docx/officecli/pandoc), PDFs, or for creating/merging documents."
---

# Read legacy .doc files (Word 97-2003 binary)

One job: open a `.doc`, print its content as Markdown, close it. Read-only.

> Script paths below are relative to this skill's directory.

## Requirements

- **Windows + MS Word desktop installed.** The script uses Word COM
  (`Word.Application → Documents.Open`) — Word reads the binary `.doc`
  **native in memory**, there is no conversion step.
- Word missing → run `setup.ps1` (installs Word-only via Office Deployment
  Tool) or ask the user to install/activate Microsoft 365.

## Read a .doc file

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/read-doc.ps1 -Path "C:\ho-so\QD-phe-duyet.doc"
```

Output: Markdown on stdout — paragraphs as plain lines, tables as Markdown
tables (first row = header). Capture it and answer the user's question
(summarize, find clauses, compare...). Use the full path, quote it.

## Rules

- **Only read.** Never merge into a `.doc`, never save/modify the source, never
  convert it to `.docx` — this skill exists precisely so reading does NOT go
  through a conversion pipeline (textutil/LibreOffice headless are *convert*
  tools, different job, used by build scripts).
- **Not for `.docx`.** Those are ZIP/XML — use `office-docx`, `officecli` or
  `pandoc -t markdown file.docx` (faster).
- **Formatting is lost by design** — bold/italic/headings, page layout, images
  are not preserved. Content + tables is the contract.
- **Known limits**: cells merged across rows/columns may repeat or shift in
  the Markdown table; a cell spanning many lines is flattened to one line.
  If the user needs exact layout, tell them this skill reads content only.
