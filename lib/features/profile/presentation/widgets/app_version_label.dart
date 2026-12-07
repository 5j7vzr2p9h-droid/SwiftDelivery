import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

/// The installed version, which the support asks for. Nothing while it's read.
final class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({super.key});

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

final class _AppVersionLabelState extends State<AppVersionLabel> {
  // Read once, not on every rebuild of the account's tab.
  final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  FutureBuilder<PackageInfo> build(BuildContext context)
  => FutureBuilder<PackageInfo>(
    future: _packageInfo,
    builder: (BuildContext context, AsyncSnapshot<PackageInfo> snapshot)
    => switch(snapshot.data){
      final PackageInfo info => Text(
        context.l10n.appVersion("${info.version} (${info.buildNumber})"),
        textAlign: .center,
        style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
      ),
      null => const SizedBox.shrink()
    }
  );
}
