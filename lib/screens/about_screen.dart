import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../l10n/app_localizations.dart';
import '../services/self_update_service.dart';
import '../theme/neo_theme.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_dialog.dart';
import '../widgets/neo_toast.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  bool _checking = false;
  final _updateService = SelfUpdateService();

  Future<void> _checkUpdate() async {
    setState(() => _checking = true);
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final result = await _updateService.checkForUpdate(currentVersion);

      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;

      if (result.updateAvailable) {
        if (!mounted) return;
        _showUpdateDialog(result, l10n);
      } else {
        _showUpToDateDialog(currentVersion, l10n);
      }
    } on NoReleaseException {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      showNeoDialog(
        context: context,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoDialogTitle(l10n.translate('info')),
            Text(l10n.translate('no_release'),
                style: NeoText.body(13, color: Neo.ink(context))),
            NeoDialogActions(
              children: [
                NeoButton(
                  label: l10n.translate('close'),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      NeoToast.show(context, l10n.translate('error_update'));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _showUpdateDialog(UpdateCheckResult result, AppLocalizations l10n) {
    showNeoDialog(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeoDialogTitle(l10n.translate('update_available')),
          Text('${l10n.translate('update_msg')} ${result.latestVersion}',
              style: NeoText.body(13, color: Neo.ink(context))),
          if (result.apkUrl == null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.translate('no_apk_asset'),
                style: NeoText.label(10, color: NeoColors.neutral),
              ),
            ),
          NeoDialogActions(
            children: [
              NeoButton(
                label: l10n.translate('later'),
                variant: NeoButtonVariant.secondary,
                onPressed: () => Navigator.pop(context),
              ),
              if (result.apkUrl != null) ...[
                NeoButton(
                  label: l10n.translate('download'),
                  icon: LucideIcons.download,
                  onPressed: () {
                    Navigator.pop(context);
                    _downloadAndInstall(result.apkUrl!);
                  },
                ),
              ] else ...[
                NeoButton(
                  label: l10n.translate('open_github'),
                  icon: LucideIcons.externalLink,
                  onPressed: () {
                    Navigator.pop(context);
                    _openGithub(result.htmlUrl ?? '');
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showUpToDateDialog(String currentVersion, AppLocalizations l10n) {
    showNeoDialog(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeoDialogTitle(l10n.translate('up_to_date')),
          Text('${l10n.translate('up_to_date_msg')} ($currentVersion).',
              style: NeoText.body(13, color: Neo.ink(context))),
          NeoDialogActions(
            children: [
              NeoButton(
                label: l10n.translate('close'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall(String apkUrl) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    final progressNotifier = ValueNotifier<double>(0);
    final downloadedBytes = ValueNotifier<int>(0);
    final totalBytes = ValueNotifier<int>(0);
    bool cancelled = false;

    // Tampilkan dialog progress
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Neo.paper(ctx),
                borderRadius: BorderRadius.circular(NeoRadius.lg),
                border: NeoBorders.xl(Neo.ink(ctx)),
                boxShadow: NeoShadows.xl(Neo.ink(ctx)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.translate('downloading'),
                      style: NeoText.display(16, color: Neo.ink(ctx))),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<double>(
                    valueListenable: progressNotifier,
                    builder: (_, progress, _) {
                      final pct = (progress * 100).toStringAsFixed(0);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('$pct%',
                                  style: NeoText.label(11,
                                      color: Neo.ink(ctx))),
                              ValueListenableBuilder<int>(
                                valueListenable: totalBytes,
                                builder: (_, total, _) {
                                  if (total == 0) return const SizedBox();
                                  return ValueListenableBuilder<int>(
                                    valueListenable: downloadedBytes,
                                    builder: (_, downloaded, _) {
                                      return Text(
                                        '${_formatBytes(downloaded)} / ${_formatBytes(total)}',
                                        style: NeoText.label(9,
                                            color: Neo.ink(ctx)
                                                .withValues(alpha: 0.6)),
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress > 0 ? progress : null,
                              minHeight: 10,
                              backgroundColor: Neo.ink(ctx).withValues(alpha: 0.15),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                NeoColors.primary,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      NeoButton(
                        label: l10n.translate('cancel'),
                        variant: NeoButtonVariant.secondary,
                        compact: true,
                        onPressed: () {
                          cancelled = true;
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    try {
      final path = await _updateService.downloadApk(
        apkUrl,
        (progress) {
          progressNotifier.value = progress.progress ?? 0;
          downloadedBytes.value = progress.downloaded;
          totalBytes.value = progress.total;
        },
      );

      if (!mounted) return;

      // Jika user membatalkan setelah download selesai, hapus berkas APK
      if (cancelled) {
        await File(path).delete();
        return;
      }

      // Tutup dialog progress
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Buka installer
      final installed = await _updateService.launchInstaller(path);

      if (!mounted) return;

      if (installed) {
        NeoToast.show(context, l10n.translate('install_prompt'));
      } else {
        NeoToast.show(context, l10n.translate('install_failed'));
      }
    } catch (e) {
      if (!mounted) return;
      // Tutup dialog progress jika masih terbuka
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      NeoToast.show(context, l10n.translate('download_failed'));
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _openGithub(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ink = Neo.ink(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l10n.translate('about'),
            style: NeoText.display(18, color: ink)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: NeoColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  border: NeoBorders.thick(ink),
                  boxShadow: NeoShadows.md(ink),
                ),
                child: Icon(LucideIcons.wallet, size: 48,
                    color: NeoColors.inkLight),
              ),
              const SizedBox(height: 24),
              Text('CASH FLOW', style: NeoText.display(24, color: ink)),
              const SizedBox(height: 8),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Text(
                      '${l10n.translate('version')} ${snapshot.data!.version}+${snapshot.data!.buildNumber}',
                      style: NeoText.label(11,
                          color: ink.withValues(alpha: 0.6)),
                    );
                  }
                  return const SizedBox();
                },
              ),
              const SizedBox(height: 40),
              NeoButton(
                label: _checking
                    ? l10n.translate('checking')
                    : l10n.translate('check_update'),
                icon: LucideIcons.download,
                loading: _checking,
                expanded: true,
                onPressed: _checking ? null : _checkUpdate,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.translate('made_with'),
                style: NeoText.body(11, color: ink.withValues(alpha: 0.5)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
