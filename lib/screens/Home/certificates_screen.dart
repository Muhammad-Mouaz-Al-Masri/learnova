import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/certificate_model.dart';
import 'package:learnova/state_mangment/home_page/certificates_screen_provider.dart';
import 'package:learnova/widgets/loading_widget.dart';
import 'package:provider/provider.dart';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    return ChangeNotifierProvider(
      create: (_) => CertificatesScreenProvider(),
      child: Scaffold(
        backgroundColor: backgroundColor,

        // ============================================================
        // APP BAR
        // ============================================================
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,

          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.workspace_premium_outlined,
                color: primaryColor,
                size: 20,
              ),
            ),
          ),

          leadingWidth: 60,

          title: Text(
            'learnova'.tr(),
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),

          actions: const [SizedBox(width: 8)],
        ),

        // ============================================================
        // BODY
        // ============================================================
        body: Consumer<CertificatesScreenProvider>(
          builder: (context, provider, child) {
            // --------------------------------------------------------
            // LOADING
            // --------------------------------------------------------

            if (provider.isLoading) {
              return const LoadingWidget();
            }

            // --------------------------------------------------------
            // ERROR
            // --------------------------------------------------------

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'error'.tr(args: [provider.error!]),
                      style: TextStyle(color: textColor),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: () => provider.fetchCertificates(),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),

                      child: Text(
                        'retry'.tr(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            }

            // ========================================================
            // CONTENT
            // ========================================================

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const SizedBox(height: 10),

                  // --------------------------------------------------
                  // TITLE
                  // --------------------------------------------------
                  Text(
                    'certificates_screen_title'.tr(),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // --------------------------------------------------
                  // SUBTITLE
                  // --------------------------------------------------
                  Text(
                    'celebrate_achievements'.tr(args: [provider.studentName]),
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryTextColor,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --------------------------------------------------
                  // STATISTICS
                  // --------------------------------------------------
                  _buildStatsGrid(
                    provider,
                    primaryColor,
                    textColor,
                    secondaryTextColor,
                  ),

                  const SizedBox(height: 24),

                  // --------------------------------------------------
                  // CERTIFICATES
                  // --------------------------------------------------
                  if (provider.certificates.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),

                      child: Center(
                        child: Text(
                          'no_certificates'.tr(),
                          style: TextStyle(color: secondaryTextColor),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),

                      itemCount: provider.certificates.length,

                      itemBuilder: (context, index) {
                        final cert = provider.certificates[index];

                        return _buildCertificateCard(
                          context,
                          cert,
                          primaryColor,
                          cardColor,
                          textColor,
                          secondaryTextColor,
                        );
                      },
                    ),

                  const SizedBox(height: 8),

                  // --------------------------------------------------
                  // MILESTONE
                  // --------------------------------------------------
                  _buildMilestoneCard(
                    provider,
                    primaryColor,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ================================================================
  // STATISTICS
  // ================================================================

  Widget _buildStatsGrid(
    CertificatesScreenProvider provider,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                'total_earned'.tr(),
                '${provider.totalEarned}',
                primaryColor,
                textColor,
                secondaryTextColor,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildStatItem(
                'last_completed'.tr(),
                provider.lastCompleted,
                primaryColor,
                textColor,
                secondaryTextColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: secondaryTextColor,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ================================================================
  // CERTIFICATE CARD
  // ================================================================

  Widget _buildCertificateCard(
    BuildContext context,
    CertificateModel cert,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),

      padding: const EdgeInsets.all(12),

      child: Column(
        children: [
          // ----------------------------------------------------------
          // IMAGE
          // ----------------------------------------------------------
          GestureDetector(
            onTap: () {
              if (cert.imageBytes != null) {
                _showFullImage(context, cert.imageBytes!, cert.courseTitle);
              }
            },

            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),

              child: AspectRatio(
                aspectRatio: 1.6,

                child: Container(
                  color: cardColor,

                  child: cert.imageBytes != null
                      ? Image.memory(cert.imageBytes!, fit: BoxFit.cover)
                      : Stack(
                          alignment: Alignment.center,

                          children: [
                            Icon(
                              Icons.card_membership_rounded,
                              size: 48,
                              color: primaryColor,
                            ),

                            Positioned(
                              bottom: 8,
                              right: 8,

                              child: Container(
                                padding: const EdgeInsets.all(4),

                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.8),
                                  shape: BoxShape.circle,
                                ),

                                child: const Icon(
                                  Icons.visibility,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ----------------------------------------------------------
          // INFORMATION
          // ----------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: Text(
                        cert.courseTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          height: 1.25,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(6),

                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.verified_rounded,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Text(
                  cert.issuedAt,
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      flex: 2,

                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _openCertificate(context, cert.downloadUrl),

                        icon: const Icon(Icons.download_rounded, size: 16),

                        label: Text('download_pdf'.tr()),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // MILESTONE CARD
  // ================================================================

  Widget _buildMilestoneCard(
    CertificatesScreenProvider provider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Column(
              children: [
                Icon(Icons.school_rounded, color: primaryColor, size: 28),

                const SizedBox(height: 6),

                Text(
                  'keep_learning'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  'certificates_earned'.tr(args: ['${provider.totalEarned}']),
                  style: TextStyle(fontSize: 10, color: secondaryTextColor),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(
              children: [
                Text(
                  'keep_it_up'.tr(args: [provider.studentName]),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'finish_another_course'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // FULL IMAGE
  // ================================================================

  void _showFullImage(
    BuildContext context,
    Uint8List imageBytes,
    String title,
  ) {
    showDialog(
      context: context,

      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            AppBar(
              title: Text(title, overflow: TextOverflow.ellipsis),

              backgroundColor: Colors.transparent,

              elevation: 0,

              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            InteractiveViewer(child: Image.memory(imageBytes)),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // DOWNLOAD AND OPEN PDF
  // ================================================================

  Future<void> _openCertificate(BuildContext context, String url) async {
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('opening_certificate'.tr())));

      final dio = Dio();

      final dir = await getTemporaryDirectory();

      final filePath =
          '${dir.path}/cert_${DateTime.now().millisecondsSinceEpoch}.pdf';

      await dio.download(url, filePath);

      final result = await OpenFilex.open(filePath);

      if (result.type != ResultType.done) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('could_not_open_file'.tr(args: [result.message])),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('error'.tr(args: ['$e']))));
      }
    }
  }
}
