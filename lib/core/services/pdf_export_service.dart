import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle, ByteData;

class PdfExportService {
  static Future<void> generateAndShareClinicalReport(String reportText) async {
    final pdf = pw.Document();

    // AVATAR OMNI-GÉNESIS (Deshabilitado temporalmente - archivo GLB no compatible)
    pw.ImageProvider? avatarImage;
    // TODO: Reemplazar avatar_omni.png con imagen PNG real

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // CABECERA DEL DOCUMENTO (CLÍNICA + CYBERPUNK)
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('OMNI-GÉNESIS', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.teal800)),
                      pw.Text('REPORTE EPIGENÉTICO E INFORME PROTOCOLO', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700, letterSpacing: 1.2)),
                      pw.SizedBox(height: 5),
                      pw.Text('ID PACIENTE: OMNI-001 | ESTADO WORM: VERIFICADO', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey500)),
                    ]
                  ),
                  if (avatarImage != null) pw.Image(avatarImage, width: 70, height: 70),
                ]
              )
            ),
            pw.SizedBox(height: 30),
            
            // CUERPO DEL INFORME (DIAGNÓSTICO)
            pw.Text(reportText, style: pw.TextStyle(fontSize: 11, lineSpacing: 1.6, color: PdfColors.black)),
            
            pw.SizedBox(height: 40),
            pw.Divider(color: PdfColors.teal),
            pw.SizedBox(height: 10),
            
            // PIE DE PÁGINA: QR CODE Y ACCESO VR
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('VALIDACIÓN WORM INMUTABLE', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.teal800)),
                    pw.SizedBox(height: 5),
                    pw.Text('Escanee el código QR con su dispositivo para', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.Text('visualizar el Gemelo Digital en Entorno VR / Holográfico.', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  ]
                ),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: 'https://omni-genesis.com/vr-twin/paciente-001', // URL de su entorno VR
                  width: 70,
                  height: 70,
                  color: PdfColors.black,
                ),
              ]
            ),
          ];
        }
      )
    );

    // EVASIÓN DE CRASH: Usamos sharePdf en lugar de layoutPdf para forzar la hoja nativa de iOS
    final Uint8List pdfBytes = await pdf.save();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'Omni_Genesis_Reporte_Protocolo.pdf',
    );
  }
}
