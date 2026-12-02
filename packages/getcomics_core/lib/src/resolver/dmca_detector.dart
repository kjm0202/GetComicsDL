import 'dart:convert';

import '../models/download_task.dart';

/// Detects DMCA takedowns, dead links, anti-bot walls, and HTML error traps.
class DmcaDetector {
  static const _dmcaKeywords = [
    'dmca',
    'copyright',
    'removed for violation',
    'file_not_found',
    'file has been removed',
    'has been deleted',
    'invalid or deleted',
    'file does not exist',
    'no longer available',
    'file not found',
    'link expired',
    'this file has expired',
    'violated our terms',
  ];

  static const _antiBotKeywords = [
    'cf-turnstile',
    'challenge-platform',
    'just a moment...',
    'checking your browser',
    'hcaptcha',
    'g-recaptcha',
    'verify you are human',
  ];

  static const _loginKeywords = [
    'sign in to download',
    'login required',
    'please log in to download',
  ];

  static const _archiveExtensions = {
    '.cbz',
    '.cbr',
    '.cb7',
    '.cbt',
    '.zip',
    '.rar',
    '.7z',
    '.pdf',
    '.epub',
  };

  /// Maps HTTP failure status codes to [MirrorFailureReason].
  static MirrorFailureReason classifyHttpStatus(
    int statusCode, {
    String? bodySnippet,
  }) {
    if (statusCode == 451) return MirrorFailureReason.dmcaOrRemoved;
    if (statusCode == 410 || statusCode == 404) {
      if (bodySnippet != null) {
        final detected = detectFailureFromHtmlBody(bodySnippet);
        if (detected != null) return detected;
      }
      return MirrorFailureReason.notFound;
    }
    if (statusCode == 429 || statusCode == 503) {
      if (bodySnippet != null) {
        final lower = bodySnippet.toLowerCase();
        for (final k in _antiBotKeywords) {
          if (lower.contains(k)) return MirrorFailureReason.blockedByAntiBot;
        }
      }
      return MirrorFailureReason.rateLimited;
    }
    if (statusCode == 403 || statusCode == 401) {
      if (bodySnippet != null) {
        final detected = detectFailureFromHtmlBody(bodySnippet);
        if (detected != null) return detected;
      }
      return MirrorFailureReason.dmcaOrRemoved;
    }
    return MirrorFailureReason.networkError;
  }

  static bool isHtmlContentType(String? contentType) {
    if (contentType == null) return false;
    final lower = contentType.toLowerCase();
    return lower.contains('text/html') ||
        lower.contains('application/xhtml+xml');
  }

  /// Checks whether first bytes of a payload look like an HTML page.
  static bool looksLikeHtmlBytes(List<int> bytes) {
    if (bytes.isEmpty) return false;
    final head = utf8.decode(bytes.take(256).toList(), allowMalformed: true).trimLeft().toLowerCase();
    return head.startsWith('<!doctype html') ||
        head.startsWith('<html') ||
        head.startsWith('<head') ||
        head.startsWith('<script');
  }

  static bool isArchiveFileName(String? fileName) {
    if (fileName == null || fileName.isEmpty) return false;
    final lower = fileName.toLowerCase();
    for (final ext in _archiveExtensions) {
      if (lower.endsWith(ext)) return true;
    }
    return false;
  }

  /// Inspects an HTML snippet for DMCA/removal, anti-bot challenge, or login wall.
  static MirrorFailureReason? detectFailureFromHtmlBody(String bodySnippet) {
    final lower = bodySnippet.toLowerCase();
    for (final k in _antiBotKeywords) {
      if (lower.contains(k)) return MirrorFailureReason.blockedByAntiBot;
    }
    for (final k in _loginKeywords) {
      if (lower.contains(k)) return MirrorFailureReason.requiresLogin;
    }
    for (final k in _dmcaKeywords) {
      if (lower.contains(k)) {
        if (k.contains('expired')) return MirrorFailureReason.expiredLink;
        return MirrorFailureReason.dmcaOrRemoved;
      }
    }
    return null;
  }
}
