import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  runApp(const MaterialApp(home: InvoiceApp()));
}

class InvoiceApp extends StatefulWidget {
  const InvoiceApp({super.key});

  @override
  State<InvoiceApp> createState() => _InvoiceAppState();
}

class _InvoiceAppState extends State<InvoiceApp> {
  // Controllers
  final TextEditingController vehicleController = TextEditingController();
  final TextEditingController invoiceNumController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  /// Generates the PDF and saves it to the device storage
  Future<void> _savePdfFile() async {
    try {
      final pdf = pw.Document();

      // --- PDF Layout Design ---
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text("TAX INVOICE", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                ),
                pw.SizedBox(height: 20),
                pw.Table(
                  border: pw.TableBorder.all(),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(1),
                    1: const pw.FlexColumnWidth(2),
                  },
                  children: [
                    pw.TableRow(children: [_buildCell("Invoice Number"), _buildCell(invoiceNumController.text)]),
                    pw.TableRow(children: [_buildCell("Vehicle Number"), _buildCell(vehicleController.text)]),
                    pw.TableRow(children: [_buildCell("Weight"), _buildCell(weightController.text)]),
                    pw.TableRow(children: [_buildCell("Amount"), _buildCell(amountController.text)]),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text("Generated via Flutter"),
              ],
            );
          },
        ),
      );

      // --- Saving Logic ---
      Directory? directory;

      if (Platform.isAndroid) {
        // Save to External Storage (accessible via file manager)
        // Path: Android/data/com.your.package/files/
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        // Save to Application Documents
        directory = await getApplicationDocumentsDirectory();
      }

      // Fallback if directory is null
      directory ??= await getApplicationDocumentsDirectory();

      final String path = directory.path;
      final String fileName = 'invoice_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final File file = File('$path/$fileName');

      // Write the file
      await file.writeAsBytes(await pdf.save());

      // --- Toast Message (SnackBar) ---
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to: $path/$fileName'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {}, // Dismiss
            ),
          ),
        );
      }
    } catch (e) {
      // Error Handling
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving PDF: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  pw.Widget _buildCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8.0),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Invoice Generator")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: invoiceNumController,
                decoration: const InputDecoration(labelText: "Invoice Number"),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: vehicleController,
                decoration: const InputDecoration(labelText: "Vehicle Number"),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: weightController,
                decoration: const InputDecoration(labelText: "Weight"),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: amountController,
                decoration: const InputDecoration(labelText: "Amount"),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _savePdfFile(); // Calls the save logic
                    }
                  },
                  icon: const Icon(Icons.save_alt),
                  label: const Text("Save PDF"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}