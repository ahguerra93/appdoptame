import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/blue_section_header.dart';
import '../../../config/routing/router.dart';
import '../../pets/presentation/preview_card.dart';
import 'admin_requests.dart';

enum _RequestPeriod { current, past }

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({
    required this.category,
    required this.detailRouteName,
    super.key,
  });

  final AdminRequestCategory category;
  final String detailRouteName;

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  var _period = _RequestPeriod.current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;

    return ColoredBox(
      color: background,
      child: ListView(
        key: PageStorageKey(widget.category),
        padding: EdgeInsets.zero,
        children: [
          BlueSectionHeader(
            contentBackground: background,
            child: Row(
              spacing: AppDimens.space8,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Administración',
                      style: AppTextStyles.greeting.copyWith(
                        fontSize: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.square(44),
                  ),
                  tooltip: 'Perfil',
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                  icon: const Icon(Icons.person_rounded),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.space16,
                    0,
                    AppDimens.space16,
                    AppDimens.space16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppDimens.space16,
                    children: [
                      SegmentedButton<_RequestPeriod>(
                        expandedInsets: EdgeInsets.zero,
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.space4,
                            vertical: AppDimens.space8,
                          ),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: _RequestPeriod.current,
                            label: Text(
                              'Solicitudes actuales',
                              textAlign: TextAlign.center,
                            ),
                          ),
                          ButtonSegment(
                            value: _RequestPeriod.past,
                            label: Text(
                              'Solicitudes pasadas',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        selected: {_period},
                        onSelectionChanged: (selection) =>
                            setState(() => _period = selection.single),
                      ),
                      for (final request in widget.category.requests)
                        PreviewCardSurface(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.space8,
                              vertical: AppDimens.space4,
                            ),
                            horizontalTitleGap: AppDimens.space8,
                            titleTextStyle: theme.textTheme.headlineMedium,
                            title: Text(request.subject),
                            subtitle: Text('Solicitante: ${request.applicant}'),
                            leading: const CircleAvatar(
                              radius: 26,
                              child: Icon(Icons.person_outline_rounded),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.pushNamed(
                              widget.detailRouteName,
                              pathParameters: {
                                AppRoutes.adminRequestId: request.id,
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _sampleImages = [
  (label: 'Foto con ID', asset: 'assets/images/admin-sample-photo.png'),
  (label: 'Identificación oficial', asset: 'assets/images/admin-sample-id.png'),
  (
    label: 'Comprobante de domicilio',
    asset: 'assets/images/admin-sample-address.png',
  ),
];

class AdminRequestDetailScreen extends StatelessWidget {
  const AdminRequestDetailScreen({
    required this.category,
    required this.requestId,
    super.key,
  });

  final AdminRequestCategory category;
  final String requestId;

  void _approve(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Aprobación de demostración')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final request = category.requests
        .where((request) => request.id == requestId)
        .firstOrNull;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Solicitud'),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimens.space16,
                children: [
                  if (request == null)
                    const Text('Esta solicitud ya no está disponible.')
                  else ...[
                    Semantics(
                      header: true,
                      child: Text(
                        request.applicant,
                        style: textTheme.headlineLarge,
                      ),
                    ),
                    Text('${category.subjectLabel}: ${request.subject}'),
                    for (final sample in _sampleImages)
                      PreviewCardSurface(
                        child: Padding(
                          padding: const EdgeInsets.all(AppDimens.space16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppDimens.space8,
                            children: [
                              Text(sample.label, style: textTheme.titleMedium),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radius12,
                                ),
                                child: Image.asset(
                                  sample.asset,
                                  fit: BoxFit.fitWidth,
                                  semanticLabel:
                                      'Imagen de muestra: ${sample.label}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    FilledButton(
                      onPressed: () => _approve(context),
                      child: const Text('Aprobar'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
