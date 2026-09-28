import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:louvor_app/core/theme/app_theme.dart';
import 'package:louvor_app/core/widgets/feedback/app_error_view.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const detail =
      'AuthRetryableFetchException(message: ClientException: Failed to fetch, '
      'uri=https://example.supabase.co/auth/v1/token?grant_type=refresh_token, '
      'statusCode: null)';

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('keeps the backend error collapsed until details are opened', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      wrap(
        AppErrorView(
          message: 'Não foi possível carregar as músicas.',
          detail: detail,
          onRetry: () => retries++,
        ),
      ),
    );

    expect(find.text('Não foi possível carregar as músicas.'), findsOneWidget);
    expect(find.text('Ver detalhes'), findsOneWidget);
    expect(find.textContaining('Failed to fetch'), findsNothing);
    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Ver detalhes'));
    await tester.pump();

    expect(find.textContaining('Failed to fetch'), findsOneWidget);

    await tester.tap(find.text('Ver detalhes'));
    await tester.pump();

    expect(find.textContaining('Failed to fetch'), findsNothing);

    await tester.tap(find.text('Tentar novamente'));
    expect(retries, 1);
  });
}
