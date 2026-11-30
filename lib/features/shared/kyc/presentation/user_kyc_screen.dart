import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/primary_button.dart';

class UserKycScreen extends StatefulWidget {
  final bool isHost;

  const UserKycScreen({super.key, this.isHost = false});

  @override
  State<UserKycScreen> createState() => _UserKycScreenState();
}

class _UserKycScreenState extends State<UserKycScreen> {
  String _status = 'UNDER_REVIEW'; // PENDING, UNDER_REVIEW, VERIFIED, REJECTED
  bool _isSubmitting = false;

  final Map<String, _DocItem> _documents = {
    'Driving Licence (Front)': _DocItem(
      isUploaded: true,
      fileName: 'DL_Front_2024.jpg',
      uploadDate: 'Uploaded on 28 Nov 2026',
    ),
    'Driving Licence (Back)': _DocItem(
      isUploaded: true,
      fileName: 'DL_Back_2024.jpg',
      uploadDate: 'Uploaded on 28 Nov 2026',
    ),
    'Aadhaar / ID Card': _DocItem(
      isUploaded: true,
      fileName: 'Aadhaar_Card_Verified.pdf',
      uploadDate: 'Uploaded on 28 Nov 2026',
    ),
    'Live Selfie': _DocItem(
      isUploaded: true,
      fileName: 'Live_Selfie_Check.jpg',
      uploadDate: 'Uploaded on 28 Nov 2026',
    ),
    'PAN Card': _DocItem(
      isUploaded: true,
      fileName: 'PAN_Card_Govt.jpg',
      uploadDate: 'Uploaded on 28 Nov 2026',
    ),
  };

  Future<void> _pickDocument(String docKey, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _documents[docKey] = _DocItem(
            isUploaded: true,
            fileName: pickedFile.name.isNotEmpty
                ? pickedFile.name
                : '${docKey.replaceAll(' ', '_')}_uploaded.jpg',
            uploadDate: 'Updated just now',
            localFilePath: pickedFile.path,
            localBytes: bytes,
          );
        });

        if (mounted) {
          ToastService.showSuccess(
            context,
            source == ImageSource.camera
                ? '$docKey photo captured successfully!'
                : '$docKey uploaded from files!',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('MissingPluginException')) {
          setState(() {
            _documents[docKey] = _DocItem(
              isUploaded: true,
              fileName: '${docKey.replaceAll(' ', '_')}_New.jpg',
              uploadDate: 'Updated just now',
            );
          });
          ToastService.showSuccess(
            context,
            '$docKey updated! (Note: Restart/re-run the app in Android Studio to enable native camera hardware)',
          );
        } else {
          ToastService.showError(context, 'Unable to pick file: $e');
        }
      }
    }
  }

  void _showDocumentActionSheet(String docKey) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Replace $docKey',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.softOrange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.photo_camera_rounded, color: AppColors.primaryOrange),
                ),
                title: const Text('Capture with Camera', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: const Text('Take a clear live photo of the document', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickDocument(docKey, ImageSource.camera);
                },
              ),
              const Divider(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.softOrange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.upload_file_rounded, color: AppColors.primaryOrange),
                ),
                title: const Text('Choose PDF / Image from Files', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: const Text('Upload PDF, JPG or PNG up to 10MB', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickDocument(docKey, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _previewDocument(String docKey, _DocItem doc) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      docKey,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: doc.localBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          doc.localBytes!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              doc.fileName.endsWith('.pdf') ? Icons.picture_as_pdf_rounded : Icons.badge_outlined,
                              size: 48,
                              color: AppColors.primaryOrange,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                doc.fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkNavy,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Verified Government Document',
                              style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        _status,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFFB45309)),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Last Uploaded', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        doc.uploadDate,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showDocumentActionSheet(docKey);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Replace', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitKyc() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _status = 'UNDER_REVIEW';
    });
    ToastService.showSuccess(
      context,
      'All documents submitted successfully. Verification status is Under Review.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.isHost ? 'Host Partner KYC' : 'Customer Verification (KYC)',
          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Status Card (Exact visual style from screenshot)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_outlined,
                      color: Color(0xFFEA580C),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'KYC Status: ',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.hourglass_top_rounded, size: 12, color: Color(0xFFB45309)),
                                  const SizedBox(width: 4),
                                  Text(
                                    _status,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFB45309),
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Our compliance team is reviewing your documents (usually takes < 15 mins).',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Submitted Documents',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Documents List
            ..._documents.entries.map((e) {
              final docKey = e.key;
              final doc = e.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x060F172A),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _previewDocument(docKey, doc),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          // Green verified checkmark badge or custom thumbnail
                          if (doc.localBytes != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.memory(
                                doc.localBytes!,
                                width: 28,
                                height: 28,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Color(0xFFECFDF5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_circle_outline_rounded,
                                color: Color(0xFF059669),
                                size: 22,
                              ),
                            ),
                          const SizedBox(width: 14),

                          // Document Title & File Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  docKey,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  doc.uploadDate,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Replace Action Button
                          InkWell(
                            onTap: () => _showDocumentActionSheet(docKey),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Replace',
                                style: TextStyle(
                                  color: Color(0xFFFF7900),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 18),

            // 3. Re-Submit Documents CTA
            PrimaryButton(
              text: 'Re-Submit Documents',
              isLoading: _isSubmitting,
              onPressed: _submitKyc,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _DocItem {
  final bool isUploaded;
  final String fileName;
  final String uploadDate;
  final String? localFilePath;
  final Uint8List? localBytes;

  _DocItem({
    required this.isUploaded,
    required this.fileName,
    required this.uploadDate,
    this.localFilePath,
    this.localBytes,
  });
}
