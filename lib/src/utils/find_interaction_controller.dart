import 'dart:async';
import 'dart:convert';

/// Controller for finding and highlighting text inside the WebView.
class FindInteractionController {
  /// Creates a FindInteractionController attached to a JS evaluator function.
  FindInteractionController({
    required this.evaluateJavascript,
  });

  /// Function to evaluate JavaScript in the WebView.
  final Future<String?> Function(String script) evaluateJavascript;

  /// Injected script to search DOM text nodes and highlight matches.
  static const String _findScript = r'''
(function() {
  if (!window.__webview_ultra_finder) {
    window.__webview_ultra_finder = {
      matches: [],
      currentIndex: -1,
      clear: function() {
        var highlights = document.querySelectorAll('.__webview_ultra_highlight');
        highlights.forEach(function(el) {
          var parent = el.parentNode;
          if (parent) {
            parent.replaceChild(document.createTextNode(el.textContent), el);
            parent.normalize();
          }
        });
        this.matches = [];
        this.currentIndex = -1;
      },
      find: function(text) {
        this.clear();
        if (!text || text.trim() === '') return 0;
        
        var query = text.toLowerCase();
        var walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, null, false);
        var node;
        var nodesToReplace = [];

        while (node = walker.nextNode()) {
          var content = node.nodeValue;
          if (content && content.toLowerCase().indexOf(query) !== -1) {
            nodesToReplace.push(node);
          }
        }

        var matchCount = 0;
        for (var i = 0; i < nodesToReplace.length; i++) {
          var targetNode = nodesToReplace[i];
          var parent = targetNode.parentNode;
          if (!parent || parent.nodeName === 'SCRIPT' || parent.nodeName === 'STYLE') continue;

          var textContent = targetNode.nodeValue;
          var regex = new RegExp('(' + text.replace(/[-[\]{}()*+?.,\\^$|#\s]/g, '\\$&') + ')', 'gi');
          var fragment = document.createDocumentFragment();
          var lastIdx = 0;

          textContent.replace(regex, function(match, p1, offset) {
            fragment.appendChild(document.createTextNode(textContent.substring(lastIdx, offset)));
            var span = document.createElement('mark');
            span.className = '__webview_ultra_highlight';
            span.style.backgroundColor = '#ffeb3b';
            span.style.color = '#000000';
            span.textContent = match;
            fragment.appendChild(span);
            lastIdx = offset + match.length;
            matchCount++;
          });

          fragment.appendChild(document.createTextNode(textContent.substring(lastIdx)));
          parent.replaceChild(fragment, targetNode);
        }

        this.matches = Array.from(document.querySelectorAll('.__webview_ultra_highlight'));
        return this.matches.length;
      },
      next: function(forward) {
        if (this.matches.length === 0) return -1;
        if (forward) {
          this.currentIndex = (this.currentIndex + 1) % this.matches.length;
        } else {
          this.currentIndex = (this.currentIndex - 1 + this.matches.length) % this.matches.length;
        }

        for (var i = 0; i < this.matches.length; i++) {
          this.matches[i].style.backgroundColor = (i === this.currentIndex) ? '#ff9800' : '#ffeb3b';
        }

        var target = this.matches[this.currentIndex];
        if (target) {
          target.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
        return this.currentIndex;
      }
    };
  }
})();
''';

  /// Searches for [findText] on the active page. Returns the number of matches found.
  Future<int> findAll({required String findText}) async {
    final escaped = jsonEncode(findText);
    await evaluateJavascript(_findScript);
    final result = await evaluateJavascript('window.__webview_ultra_finder.find($escaped);');
    return int.tryParse(result?.replaceAll('"', '') ?? '0') ?? 0;
  }

  /// Navigates to the next or previous match. Returns active match index.
  Future<int> findNext({required bool forward}) async {
    final result = await evaluateJavascript('window.__webview_ultra_finder.next($forward);');
    return int.tryParse(result?.replaceAll('"', '') ?? '-1') ?? -1;
  }

  /// Clears all highlighted search matches on page.
  Future<void> clearMatches() async {
    await evaluateJavascript('if (window.__webview_ultra_finder) window.__webview_ultra_finder.clear();');
  }
}
