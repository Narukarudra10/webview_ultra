import 'package:flutter/foundation.dart';

/// Type of action to perform when a content blocker rule matches.
enum ContentBlockerActionType {
  /// Block the resource from loading.
  block,

  /// Hide matching CSS elements on the page.
  cssDisplayNone,

  /// Make request over HTTPS instead of HTTP.
  makeHttps,
}

/// Action to trigger upon matching a content blocker trigger.
@immutable
class ContentBlockerAction {
  /// Creates a content blocker action.
  const ContentBlockerAction({
    required this.type,
    this.selector,
  });

  /// Action type.
  final ContentBlockerActionType type;

  /// CSS selector used when [type] is [ContentBlockerActionType.cssDisplayNone].
  final String? selector;
}

/// Trigger definition for content blocking.
@immutable
class ContentBlockerTrigger {
  /// Creates a content blocker trigger.
  const ContentBlockerTrigger({
    required this.urlFilter,
    this.urlFilterIsCaseSensitive = false,
    this.resourceType = const <String>[],
    this.ifDomain = const <String>[],
    this.unlessDomain = const <String>[],
  });

  /// Regular expression string matching URLs to trigger on.
  final String urlFilter;

  /// Whether [urlFilter] regex is case sensitive.
  final bool urlFilterIsCaseSensitive;

  /// Specific resource types (e.g., image, script, stylesheet, xmlhttprequest).
  final List<String> resourceType;

  /// Domains where the rule applies.
  final List<String> ifDomain;

  /// Domains where the rule does not apply.
  final List<String> unlessDomain;

  /// Evaluates whether a given URL matches this trigger rule.
  bool matches(String url) {
    try {
      final regExp = RegExp(urlFilter, caseSensitive: urlFilterIsCaseSensitive);
      if (!regExp.hasMatch(url)) return false;

      final uri = Uri.tryParse(url);
      final host = uri?.host.toLowerCase() ?? '';

      if (unlessDomain.isNotEmpty && unlessDomain.any((d) => host.endsWith(d.toLowerCase()))) {
        return false;
      }
      if (ifDomain.isNotEmpty && !ifDomain.any((d) => host.endsWith(d.toLowerCase()))) {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Content blocker rule containing trigger and action.
@immutable
class ContentBlocker {
  /// Creates a ContentBlocker rule.
  const ContentBlocker({
    required this.trigger,
    required this.action,
  });

  /// Trigger condition.
  final ContentBlockerTrigger trigger;

  /// Action performed on match.
  final ContentBlockerAction action;
}
