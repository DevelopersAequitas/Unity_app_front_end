import re

with open(r'd:\office project\peers-unity\unity_app\lib\features\circles\utils\circle_directory_pdf_generator.dart', 'r') as f:
    content = f.read()

# Add imports
imports_to_add = """import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sync_pdf;
"""

content = content.replace("import 'package:pdf/pdf.dart';", imports_to_add + "import 'package:pdf/pdf.dart';")

# Replace from line 159 (starts with // 6. STATIC PAGE 5 & 6) down to return pdf.save();
start_marker = "// 6. STATIC PAGE 5 & 6 COMBINED: Our Belief"
end_marker = "return pdf.save();"

start_idx = content.find(start_marker)
end_idx = content.find(end_marker) + len(end_marker)

replacement = """    final dynamicBytes = await pdf.save();
    
    // Load the Canva template PDF
    final ByteData data = await rootBundle.load('assets/pdf/PGU.pdf');
    final Uint8List staticBytes = data.buffer.asUint8List();
    
    final sync_pdf.PdfDocument newDocument = sync_pdf.PdfDocument();
    final sync_pdf.PdfDocument dynamicPdf = sync_pdf.PdfDocument(inputBytes: dynamicBytes);
    final sync_pdf.PdfDocument staticPdf = sync_pdf.PdfDocument(inputBytes: staticBytes);
    
    // 1. Add dynamic pages
    for (int i = 0; i < dynamicPdf.pages.count; i++) {
      final sync_pdf.PdfPage page = dynamicPdf.pages[i];
      final sync_pdf.PdfSection section = newDocument.sections!.add();
      section.pageSettings.size = page.size;
      section.pageSettings.margins.all = 0;
      final sync_pdf.PdfPage newPage = section.pages.add();
      newPage.graphics.drawPdfTemplate(page.createTemplate(), ui.Offset.zero);
    }
    
    // 2. Add static pages from PGU.pdf
    for (int i = 0; i < staticPdf.pages.count; i++) {
      final sync_pdf.PdfPage page = staticPdf.pages[i];
      final sync_pdf.PdfSection section = newDocument.sections!.add();
      section.pageSettings.size = page.size;
      section.pageSettings.margins.all = 0;
      final sync_pdf.PdfPage newPage = section.pages.add();
      newPage.graphics.drawPdfTemplate(page.createTemplate(), ui.Offset.zero);
    }
    
    final List<int> mergedBytes = await newDocument.save();
    dynamicPdf.dispose();
    staticPdf.dispose();
    newDocument.dispose();
    
    return Uint8List.fromList(mergedBytes);"""

if start_idx != -1 and end_idx != -1:
    new_content = content[:start_idx] + replacement + content[end_idx:]
    with open(r'd:\office project\peers-unity\unity_app\lib\features\circles\utils\circle_directory_pdf_generator.dart', 'w') as f:
        f.write(new_content)
else:
    print("Could not find markers")
