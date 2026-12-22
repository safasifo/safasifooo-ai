import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../widgets/components.dart';

Future<void> showCaptureSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheet) {
    Widget row(IconData i, String t, String b, String path) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        label: '$t. $b',
        onTap: () {
          Navigator.pop(sheet);
          context.push(path);
        },
        child: SCard(
          color: SColors.surface,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: SColors.teal.withValues(alpha: .15),
                ),
                child: Icon(i, color: SColors.teal),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t, style: SText.heading),
                    Text(b, style: SText.small),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: SColors.faint),
            ],
          ),
        ),
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 14),
              child: Text('What do you want to record?', style: SText.title),
            ),
            row(
              Icons.videocam_rounded,
              'Trip',
              'Video, GPS and objects on one timeline',
              '/record',
            ),
            row(
              Icons.photo_camera_rounded,
              'Photo',
              'One picture with detected objects',
              '/smart-photo',
            ),
            row(
              Icons.near_me_rounded,
              'GPS survey',
              'Route, waypoints and notes without video',
              '/record?mode=gps',
            ),
          ],
        ),
      ),
    );
  },
);
