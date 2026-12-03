import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/chat_scroll.dart';

/// A message plays its entrance once (`animate: true`) and is then shown as it
/// is (`animate: false`). That change must not build the message again: the
/// video card was built again when the video was marked as watched, so its player
/// started again from 0.
class _Probe extends StatefulWidget {
  const _Probe();

  static int created = 0;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    _Probe.created++;
  }

  @override
  Widget build(BuildContext context) => const Text('video');
}

void main() {
  testWidgets('the end of the entrance keeps the message (no new State)', (
    tester,
  ) async {
    _Probe.created = 0;
    const probe = _Probe();
    Future<void> pump(bool animate) => tester.pumpWidget(
      MaterialApp(
        home: ChatAppear(animate: animate, child: probe),
      ),
    );
    await pump(true);
    await tester.pump(const Duration(milliseconds: 400));
    await pump(false); // the next rebuild, after the entrance
    expect(_Probe.created, 1);
    expect(find.text('video'), findsOneWidget);
  });

  testWidgets('an old message (animate: false) is shown at once, fully', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChatAppear(animate: false, child: Text('old'))),
    );
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('old'), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
  });
}
