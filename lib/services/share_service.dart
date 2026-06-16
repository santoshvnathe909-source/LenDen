import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/app_state.dart';
import '../theme.dart';
import '../models/strings.dart';

class ShareService {
  static String _borrowerSummary(AppState state, AppStrings T) {
    final lines = state.borrowers
        .map((b) => '${b.name} · ${b.phone} · ${fmtCurrency(b.balance)}')
        .join('\n');
    return '${T.appName} - Borrowers\n\n$lines';
  }

  static String _providerSummary(AppState state, AppStrings T) {
    final lines =
        state.providers.map((p) => '${p.name} · ${p.phone}').join('\n');
    return '${T.appName} - Providers\n\n$lines';
  }

  static String _productSummary(AppState state, AppStrings T) {
    final lines = state.products
        .map((p) =>
            '${p.name} · ${p.unit} · ${fmtCurrency(p.price)} · Stock: ${p.stock}')
        .join('\n');
    return '${T.appName} - Products\n\n$lines';
  }

  static Future<void> shareBorrowers(
      BuildContext context, AppState state) async {
    final T = kStrings[state.language]!;
    final text = _borrowerSummary(state, T);
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await canLaunchUrl(url)) {
        final launched =
            await launchUrl(url, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      // Try launching anyway even if canLaunch reports false
      try {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {
        // Ignore
      }
    } catch (e) {
      debugPrint('ShareBorrowers error: $e');
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Could not open WhatsApp. Check your internet connection.')));
  }

  static Future<void> shareProviders(
      BuildContext context, AppState state) async {
    final T = kStrings[state.language]!;
    final text = _providerSummary(state, T);
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await canLaunchUrl(url)) {
        final launched =
            await launchUrl(url, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      // Try launching anyway even if canLaunch reports false
      try {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {
        // Ignore
      }
    } catch (e) {
      debugPrint('ShareProviders error: $e');
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Could not open WhatsApp. Check your internet connection.')));
  }

  static Future<void> shareProducts(
      BuildContext context, AppState state) async {
    final T = kStrings[state.language]!;
    final text = _productSummary(state, T);
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await canLaunchUrl(url)) {
        final launched =
            await launchUrl(url, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      // Try launching anyway even if canLaunch reports false
      try {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {
        // Ignore
      }
    } catch (e) {
      debugPrint('ShareProducts error: $e');
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Could not open WhatsApp. Check your internet connection.')));
  }
}
