/// Offline fallbacks for the Privacy Policy and Support pages.
///
/// The screens first try to load the live URLs, but if there is no internet
/// connection these locally-bundled pages are shown instead, so Privacy Policy
/// and Support are *always* available regardless of connectivity. All pages use
/// black text on a white background.
class LegalContent {
  LegalContent._();

  static const String privacyUrl =
      'https://sungodrise.com/privacy-policy.html';
  static const String supportUrl = 'https://sungodrise.com/support.html';
  static const String supportEmail = 'support@sungodrise.com';

  static const String _style = '''
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
      html, body {
        background: #ffffff;
        color: #000000;
        margin: 0;
        padding: 18px 16px 40px 16px;
        font-family: -apple-system, Roboto, Arial, sans-serif;
        font-size: 16px;
        line-height: 1.55;
        -webkit-text-size-adjust: 100%;
      }
      h1 { font-size: 24px; margin: 0 0 6px 0; color: #000000; }
      h2 { font-size: 19px; margin: 22px 0 8px 0; color: #000000; }
      p, li { color: #000000; }
      ul { padding-left: 20px; }
      a { color: #1a5fb4; word-break: break-all; }
      .eff { color: #333333; font-size: 14px; margin-bottom: 10px; }
    </style>
  ''';

  static const String privacyHtml = '''
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">$_style</head><body>
  <h1>Privacy Policy</h1>
  <p class="eff"><strong>Effective Date:</strong> June 2026</p>
  <p>Developer ("we", "us", or "our") operates the <strong>Sun God Rise</strong>
     mobile application ("Service"). This Privacy Policy explains how information
     is collected, used, and protected when you use the Service.</p>

  <h2>Information We Collect</h2>
  <p>The Service may collect limited technical information necessary for
     operation and improvement of the application, including:</p>
  <ul>
    <li>Device type and model</li>
    <li>Operating system version</li>
    <li>Anonymous usage statistics</li>
    <li>Diagnostic and crash information</li>
    <li>IP address (when required for security and analytics purposes)</li>
  </ul>
  <p>We do not intentionally collect sensitive personal information such as
     financial account details, government-issued identification numbers, or
     biometric data.</p>

  <h2>How We Use Information</h2>
  <ul>
    <li>Provide and maintain the Service</li>
    <li>Improve app functionality and user experience</li>
    <li>Monitor application performance and stability</li>
    <li>Detect, prevent, and resolve technical issues</li>
    <li>Comply with legal obligations</li>
  </ul>

  <h2>Data Storage and Security</h2>
  <p>We take reasonable measures to protect information from unauthorized
     access, alteration, disclosure, or destruction. However, no method of
     electronic transmission or storage is completely secure.</p>

  <h2>Third-Party Services</h2>
  <p>The Service may use third-party providers for analytics, crash reporting,
     hosting, or other operational purposes. These providers may process
     information solely to provide services on our behalf.</p>

  <h2>Data Retention</h2>
  <p>We retain information only for as long as necessary to provide the Service,
     comply with legal obligations, resolve disputes, and enforce agreements.</p>

  <h2>Data Deletion</h2>
  <p>Users have the right to request deletion of their personal data. To request
     deletion of data associated with Sun God Rise, please contact us at:</p>
  <p><strong>Email:</strong> support@sungodrise.com</p>
  <p>When submitting a deletion request, please provide sufficient information to
     identify your account or device. Verified requests will be processed within
     a reasonable timeframe.</p>
  <p>If the application stores data only on the user's device, users may
     permanently delete all stored data by uninstalling the application and
     clearing the application's local storage.</p>

  <h2>Your Rights</h2>
  <p>Depending on your location, you may have rights regarding access,
     correction, deletion, restriction, or portability of your personal data
     under applicable privacy laws, including the GDPR.</p>

  <h2>Children's Privacy</h2>
  <p>The Service is not intended for children under the age of 18, and we do not
     knowingly collect personal information from children.</p>

  <h2>Changes to This Privacy Policy</h2>
  <p>We may update this Privacy Policy from time to time. Changes become
     effective when posted on this page. Users are encouraged to review this
     policy periodically.</p>

  <h2>Contact Us</h2>
  <p><strong>Developer:</strong> Sun God Rise<br>
     <strong>Email:</strong> support@sungodrise.com</p>
</body></html>
''';

  static const String supportHtml = '''
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">$_style</head><body>
  <h1>Support</h1>
  <p>Need help with <strong>Sun God Rise</strong>? We are happy to assist.</p>

  <h2>Contact Us</h2>
  <p>Please reach out with any question, bug report, or request and we will get
     back to you as soon as possible.</p>
  <p><strong>Email:</strong>
     <a href="mailto:support@sungodrise.com">support@sungodrise.com</a></p>

  <h2>Frequently Asked</h2>
  <ul>
    <li>The game works fully offline — no internet connection is required to
        play.</li>
    <li>Your best score and streaks are stored locally on your device.</li>
    <li>To reset all local data, you can reinstall the application.</li>
  </ul>
</body></html>
''';
}
