import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_date_formatter.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../widgets/invoice_item_card.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  final DioClient _dio = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _invoices = [];
  String? _downloadingInvoiceId;

  @override
  void initState() {
    super.initState();
    _fetchInvoices();
  }

  Future<void> _fetchInvoices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      dynamic res;
      try {
        res = await _dio.dio.get(ApiEndpoints.billingInvoices);
      } catch (_) {
        res = await _dio.dio.get(ApiEndpoints.myInvoices);
      }
      final data = res?.data;
      List<dynamic> raw = [];
      if (data is Map<String, dynamic>) {
        if (data['data'] is Map<String, dynamic>) {
          raw = data['data']['items'] as List? ??
              data['data']['invoices'] as List? ??
              [];
        } else if (data['data'] is List) {
          raw = data['data'] as List;
        } else if (data['items'] is List) {
          raw = data['items'] as List;
        } else if (data['invoices'] is List) {
          raw = data['invoices'] as List;
        }
      } else if (data is List) {
        raw = data;
      }
      if (mounted) {
        setState(() {
          _invoices = raw.whereType<Map<String, dynamic>>().toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to load invoices.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _downloadPdf({
    required String invoiceId,
    required String invoiceNumber,
    String? directUrl,
  }) async {
    if (_downloadingInvoiceId != null) return;

    setState(() {
      _downloadingInvoiceId = invoiceId.isNotEmpty ? invoiceId : invoiceNumber;
    });

    try {
      if (mounted) {
        AppSnackBar.showInfo(context, 'Downloading invoice $invoiceNumber...');
      }

      List<int>? fileBytes;

      // 1. Build possible download path
      String downloadPath = '';
      if (invoiceId.isNotEmpty) {
        downloadPath = ApiEndpoints.billingInvoicePdf(invoiceId);
      } else if (directUrl != null && directUrl.trim().isNotEmpty) {
        downloadPath = directUrl.trim();
      }

      if (downloadPath.isEmpty) {
        throw Exception('Invoice document ID is missing.');
      }

      // 2. Fetch via DioClient (which includes Bearer token automatically)
      try {
        final response = await _dio.dio.get<List<int>>(
          downloadPath,
          options: Options(
            responseType: ResponseType.bytes,
            headers: {
              'Accept': 'application/pdf, application/json, */*',
            },
            followRedirects: true,
          ),
        );

        if (response.data != null && response.data!.isNotEmpty) {
          final rawBytes = response.data!;
          // If response is JSON containing a redirect or CDN URL
          if (rawBytes.length > 4 && rawBytes[0] != 0x25) {
            // Not '%PDF' magic header
            try {
              final jsonStr = utf8.decode(rawBytes);
              final decoded = jsonDecode(jsonStr);
              if (decoded is Map<String, dynamic>) {
                final cdnUrl = decoded['url'] ??
                    decoded['pdf_url'] ??
                    decoded['download_url'] ??
                    decoded['data']?['url'] ??
                    decoded['data']?['pdf_url'];
                if (cdnUrl != null && cdnUrl.toString().isNotEmpty) {
                  final cdnRes = await _dio.dio.get<List<int>>(
                    cdnUrl.toString(),
                    options: Options(
                      responseType: ResponseType.bytes,
                      followRedirects: true,
                    ),
                  );
                  fileBytes = cdnRes.data;
                }
              }
            } catch (_) {}
          }
          fileBytes ??= rawBytes;
        }
      } catch (dioErr) {
        debugPrint('[InvoiceDownload] Primary Dio download failed: $dioErr');
        if (directUrl != null &&
            directUrl.isNotEmpty &&
            directUrl != downloadPath) {
          final res2 = await _dio.dio.get<List<int>>(
            directUrl,
            options: Options(
              responseType: ResponseType.bytes,
              followRedirects: true,
            ),
          );
          fileBytes = res2.data;
        } else {
          rethrow;
        }
      }

      if (fileBytes == null || fileBytes.isEmpty) {
        throw Exception('Empty invoice file received.');
      }

      // 3. Save to temporary directory
      final cleanNumber = invoiceNumber.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final fileName = 'invoice_$cleanNumber.pdf';
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsBytes(fileBytes);

      // Attempt to copy to device Downloads directory as well
      try {
        Directory? downloadsDir;
        if (Platform.isAndroid) {
          final dir = Directory('/storage/emulated/0/Download');
          if (await dir.exists()) {
            downloadsDir = dir;
          }
        }
        downloadsDir ??= await getDownloadsDirectory();
        if (downloadsDir != null && await downloadsDir.exists()) {
          final publicFile = File('${downloadsDir.path}/$fileName');
          await publicFile.writeAsBytes(fileBytes);
        }
      } catch (_) {}

      if (mounted) {
        AppSnackBar.showSuccess(
          context,
          'Invoice $invoiceNumber downloaded successfully!',
        );
      }

      // 4. In-app share & preview sheet
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(tempFile.path, mimeType: 'application/pdf', name: fileName)],
          text: 'Invoice $invoiceNumber from Peers Global',
          subject: 'Invoice $invoiceNumber',
        ),
      );
    } catch (e) {
      debugPrint('[InvoiceDownload] Error downloading invoice: $e');
      if (mounted) {
        AppSnackBar.showError(
          context,
          'Failed to download invoice. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _downloadingInvoiceId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkBackground : AppColor.lightBackground;
    final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Invoices & Receipts',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          // statusBarColor intentionally omitted: deprecated with edge-to-edge (Android 15+).
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: _fetchInvoices,
          color: AppColor.primaryBlue,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => Container(
          height: 72,
          decoration: BoxDecoration(
            color: AppColor.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.lightBorder),
          ),
        ),
      );
    }

    if (_errorMessage != null && _invoices.isEmpty) {
      return AppErrorView(
        title: 'Unable to Load Invoices',
        message: _errorMessage,
        onRetry: _fetchInvoices,
        screenName: 'Invoices & Receipts',
      );
    }

    if (_invoices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.receipt_long_outlined, size: 28, color: AppColor.primaryBlue),
              ),
              const SizedBox(height: 16),
              Text(
                'No Invoices Found',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColor.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your payment history and receipts will appear here.',
                style: AppTypography.bodySmall.copyWith(color: AppColor.lightTextSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _invoices.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _invoices[index];
        final id = item['invoice_id']?.toString() ??
            item['invoiceId']?.toString() ??
            item['zoho_invoice_id']?.toString() ??
            item['id']?.toString() ??
            '';
        final number = item['invoice_number']?.toString() ??
            item['invoiceNumber']?.toString() ??
            item['number']?.toString() ??
            'INV-#${index + 1}';
        final rawDate = item['due_date']?.toString() ??
            item['date']?.toString() ??
            item['created_time']?.toString();
        final date = rawDate != null && rawDate.isNotEmpty
            ? AppDateFormatter.format(rawDate)
            : '';
        final currency = item['currency_code']?.toString() ?? 'INR';
        final symbol = currency == 'INR' ? '₹' : '$currency ';
        final total = item['total']?.toString() ??
            item['amount']?.toString() ??
            '0';
        final amount = '$symbol$total';
        final status = item['status']?.toString().toLowerCase() ?? 'paid';
        final pdfUrl = item['pdf_url']?.toString() ??
            item['invoice_url']?.toString() ??
            item['download_url']?.toString();
        final hasDownload = (pdfUrl != null && pdfUrl.isNotEmpty) || id.isNotEmpty;
        final isDownloading = _downloadingInvoiceId != null &&
            (_downloadingInvoiceId == id || _downloadingInvoiceId == number);

        return InvoiceItemCard(
          id: id,
          number: number,
          date: date,
          amount: amount,
          status: status,
          isDownloading: isDownloading,
          onDownload: hasDownload
              ? () => _downloadPdf(
                    invoiceId: id,
                    invoiceNumber: number,
                    directUrl: pdfUrl,
                  )
              : null,
        );
      },
    );
  }
}
