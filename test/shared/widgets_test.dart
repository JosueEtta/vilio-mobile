import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/theme.dart';
import 'package:frontend/shared/widgets/buttons/buttons.dart';
import 'package:frontend/shared/widgets/chips/chips.dart';
import 'package:frontend/shared/widgets/forms/forms.dart';
import 'package:frontend/shared/widgets/cards/cards.dart';
import 'package:frontend/shared/widgets/navigation/navigation.dart';
import 'package:frontend/shared/widgets/feedback/feedback.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child) => MaterialApp(
  theme: VilioTheme.light,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('primary button renders and taps', (t) async {
    var taps = 0;
    await t.pumpWidget(
      host(VilioPrimaryButton(label: 'Buy', onPressed: () => taps++)),
    );
    await t.tap(find.text('Buy'));
    expect(taps, 1);
  });

  testWidgets('disabled and loading buttons cannot be tapped', (t) async {
    var taps = 0;
    await t.pumpWidget(
      host(
        VilioLoadingButton(
          label: 'Buy',
          onPressed: () => taps++,
          isLoading: true,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.byType(FilledButton));
    expect(taps, 0);
    await t.pumpWidget(
      host(const VilioPrimaryButton(label: 'Buy', onPressed: null)),
    );
    expect(t.widget<FilledButton>(find.byType(FilledButton)).enabled, false);
  });

  testWidgets('text field shows label, hint and error', (t) async {
    await t.pumpWidget(
      host(
        const VilioTextField(
          label: 'Email',
          hint: 'you@example.com',
          errorText: 'Enter your email',
        ),
      ),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('you@example.com'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
  });

  testWidgets('password visibility toggles', (t) async {
    await t.pumpWidget(host(const VilioPasswordField(label: 'Password')));
    bool hidden() =>
        t.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(hidden(), true);
    await t.tap(find.byTooltip('Show password'));
    await t.pump();
    expect(hidden(), false);
  });

  testWidgets('chip reflects selection', (t) async {
    Color? color() => t.widget<Text>(find.text('Poetry')).style?.color;
    await t.pumpWidget(host(const VilioChip(label: 'Poetry')));
    expect(color(), VilioColors.text);
    await t.pumpWidget(host(const VilioChip(label: 'Poetry', selected: true)));
    expect(color(), VilioColors.onPrimary);
  });

  for (final width in [320.0, 840.0]) {
    testWidgets('no overflow at $width', (t) async {
      t.view.physicalSize = Size(width, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        host(
          VilioRadioButton(
            label: 'A very long option label ' * 3,
            selected: true,
            onTap: () {},
          ),
        ),
      );
      expect(t.takeException(), isNull);
    });
  }
}
