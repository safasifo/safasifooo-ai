import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/components.dart';
import '../replay/replay_screen.dart' show leave;

const appVersion = '0.1.0';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          STopBar(title: 'About', onBack: () => leave(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              children: [
                const Center(child: SLogo(size: 128)),
                const SizedBox(height: 22),
                const Center(child: SWordmark(size: 34)),
                const SizedBox(height: 10),
                const Center(child: SSignature(size: 40)),
                const SizedBox(height: 18),
                const Text(
                  'Developed by Safa Frhna',
                  textAlign: TextAlign.center,
                  style: SText.heading,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Version $appVersion',
                  textAlign: TextAlign.center,
                  style: SText.small,
                ),
                const SizedBox(height: 28),
                const _Note(
                  'Everything stays here',
                  'Video, photos, positions and results are processed and '
                      'stored on this iPhone. Nothing is sent to a server.',
                ),
                const _Note(
                  'What positions mean',
                  'A marker shows where the phone was when an object was seen. '
                      'It is not a surveyed position of the object. Only '
                      'positions you place by hand are marked as reviewed.',
                ),
                const _Note(
                  'What detections mean',
                  'Objects are found by a general model that makes mistakes. '
                      'Check results before you rely on them.',
                ),
                const SizedBox(height: 8),
                SecondaryButton(
                  icon: Icons.description_rounded,
                  label: 'Licences and sources',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Safasifooo AI',
                    applicationVersion: appVersion,
                    applicationLegalese: 'Developed by Safa Frhna',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.title, this.body);
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: SText.heading),
          const SizedBox(height: 4),
          Text(body, style: SText.small),
        ],
      ),
    ),
  );
}
