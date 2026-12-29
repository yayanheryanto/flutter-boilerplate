import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/services/socket/socket_hub_client.dart';
import 'package:emas/features/stream_test/presentation/bloc/stream_test_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Uji coba WebSocket SocketHub (dev saja): sambungkan ke channel, lihat event
/// yang masuk, dan kirim pesan. Calon dasar koneksi live auction.
class StreamTestPage extends StatelessWidget {
  const StreamTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StreamTestCubit>(
      create: (_) => StreamTestCubit(SocketHubClient()),
      child: const _StreamTestView(),
    );
  }
}

class _StreamTestView extends StatefulWidget {
  const _StreamTestView();

  @override
  State<_StreamTestView> createState() => _StreamTestViewState();
}

class _StreamTestViewState extends State<_StreamTestView> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController(text: AppConfig.socketHubUrl);
  final _channelController = TextEditingController(text: 'orders');
  final _tokenController = TextEditingController(text: SocketHubToken.read());
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    _channelController.dispose();
    _tokenController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _connect() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    unawaited(
      context.read<StreamTestCubit>().connect(
            url: _urlController.text.trim(),
            channel: _channelController.text.trim(),
            token: _tokenController.text.trim(),
          ),
    );
  }

  void _publish() {
    if (context.read<StreamTestCubit>().publish(_messageController.text)) _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamTestCubit, StreamTestState>(
      builder: (context, state) => AppScaffoldWrapper(
        backgroundColor: AppColors.neutral50,
        appBar: AppPageBar(
          title: 'Stream',
          actions: [
            if (state.log.isNotEmpty)
              IconButton(
                tooltip: 'Bersihkan log',
                onPressed: context.read<StreamTestCubit>().clearLog,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacings.md),
                  children: [
                    if (state.status == StreamTestStatus.disconnected)
                      _buildForm()
                    else
                      _ConnectionCard(state: state),
                    const AppSpacer.md(),
                    if (state.log.isEmpty)
                      const AppText(
                        'Belum ada aktivitas.',
                        color: AppColors.neutral500,
                        textAlign: TextAlign.center,
                      ),
                    for (final entry in state.log) _LogTile(entry: entry),
                  ],
                ),
              ),
              if (state.status == StreamTestStatus.subscribed) _buildComposer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return _Card(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              controller: _urlController,
              label: 'URL',
              hint: 'ws://192.168.x.x:9997/ws',
              keyboardType: TextInputType.url,
              validator: (value) {
                final scheme = Uri.tryParse(value?.trim() ?? '')?.scheme;
                return scheme == 'ws' || scheme == 'wss' ? null : 'URL harus diawali ws:// atau wss://';
              },
            ),
            const AppSpacer.md(),
            AppTextField(
              controller: _channelController,
              label: 'Channel',
              hint: 'orders',
              validator: (value) => SocketHubClient.isValidChannel(value?.trim() ?? '')
                  ? null
                  : '1–64 karakter: huruf, angka, . _ : / -',
            ),
            const AppSpacer.md(),
            AppTextField(
              controller: _tokenController,
              label: 'App Token',
              hint: 'wsk_...',
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'App Token wajib diisi' : null,
            ),
            const AppSpacer.lg(),
            AppButton(label: 'Hubungkan', onPressed: _connect),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(AppSpacings.sm),
      child: Row(
        children: [
          Expanded(
            child: AppTextField(
              controller: _messageController,
              hint: 'Tulis pesan atau JSON',
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _publish(),
            ),
          ),
          IconButton(
            tooltip: 'Kirim',
            onPressed: _publish,
            icon: const Icon(Icons.send_rounded, color: AppColors.secondary500),
          ),
        ],
      ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  final StreamTestState state;

  const _ConnectionCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final subscribed = state.status == StreamTestStatus.subscribed;
    return _Card(
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: subscribed ? AppColors.success500 : AppColors.warning500),
          const AppSpacer.sm(horizontal: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(subscribed ? 'Terhubung' : 'Menghubungkan…', fontWeight: FontWeight.w600),
                AppText(
                  [?state.appName, '#${state.channel}'].join(' • '),
                  variant: AppTextVariant.bodySmall,
                  color: AppColors.neutral500,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: context.read<StreamTestCubit>().disconnect,
            child: Text(subscribed ? 'Putuskan' : 'Batal'),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  static final _time = DateFormat('HH:mm:ss');

  final StreamLogEntry entry;

  const _LogTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = switch (entry.kind) {
      StreamLogKind.system => AppColors.neutral500,
      StreamLogKind.event => AppColors.success600,
      StreamLogKind.sent => AppColors.secondary500,
      StreamLogKind.error => AppColors.error600,
    };
    final body = entry.body;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacings.sm),
      child: _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppText(
                    entry.title,
                    variant: AppTextVariant.bodySmall,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const AppSpacer.sm(horizontal: true),
                AppText(
                  _time.format(entry.at),
                  variant: AppTextVariant.bodySmall,
                  color: AppColors.neutral500,
                ),
              ],
            ),
            if (body != null) ...[
              const AppSpacer.xs(),
              SelectableText(body, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.neutral200),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: child,
    );
  }
}
