import os
import sys
import boto3
import mimetypes
from datetime import datetime

# Configure stdout
sys.stdout.reconfigure(encoding='utf-8')

BUCKET_NAME = 'ratnaandroidapk'
S3_FOLDER = 'pickupngo'
AWS_PROFILE = 'PrakashServerlessApi'
BASE_URL = f"https://{BUCKET_NAME}.s3.amazonaws.com/{S3_FOLDER}"

APK_FILES = [
    {
        'filename': 'PikupNGo_v1.13.apk',
        'source_path': os.path.join('build', 'app', 'outputs', 'flutter-apk', 'app-release.apk'),
        'version': 'v1.13.0',
        'build': 'Build 13',
        'date': 'December 8, 2026',
        'tag': 'LATEST RELEASE (PAYPAL FEE PASS-THROUGH)',
        'tag_color': '#003087',  # PayPal Navy
        'features': [
            'PayPal Processing Fee Pass-Through: Automatically includes PayPal standard 3.49% + $0.49 transaction fee in checkout total so net payout matches quote',
            'Streamlined PayPal & Card Checkout: Removed Zelle Pay option for a clean, automated PayPal & Debit/Credit Card checkout experience',
            'Verified Official Live PayPal Gateway: 256-bit SSL encrypted online payment processing with live Client ID',
            'Post-Delivery 6-Digit Handover PIN: Dual-sided confirmation PIN between shipper and carrier with 3-hour escrow protection'
        ]
    },
    {
        'filename': 'PikupNGo_v1.12.apk',
        'source_path': 'PikupNGo_v1.12.apk',
        'version': 'v1.12.0',
        'build': 'Build 12',
        'date': 'December 3, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Zelle Payment Admin Email Alerts: Automatically emails pikupngoaz@gmail.com from shippings@pikupngo.com with full transaction, memo, and route details upon Zelle payment submission',
            'Official Zelle Instant Bank Transfer: Direct zero-fee bank-to-bank transfers for US customers to +1 (602) 419-4720 (Pikup N Go LLC)',
            'Multi-Payment Checkout Switcher: Seamless tabbed selection between PayPal & Cards and Zelle Instant Pay',
            '1-Tap Clipboard Copying: Instant copy buttons for Zelle recipient phone (+1 602-419-4720), exact dollar amount, and unique order memo',
            'Verified Official Live PayPal Gateway: 256-bit SSL encrypted online payment processing with live Client ID',
            'Post-Delivery 6-Digit Handover PIN: Dual-sided confirmation PIN between shipper and carrier with 3-hour escrow protection'
        ]
    },
    {
        'filename': 'PikupNGo_v1.11.apk',
        'source_path': 'PikupNGo_v1.11.apk',
        'version': 'v1.11.0',
        'build': 'Build 11',
        'date': 'November 21, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Official Zelle Instant Bank Transfer: Direct zero-fee bank-to-bank transfers for US customers to +1 (602) 419-4720 (Pikup N Go LLC)',
            'Multi-Payment Checkout Switcher: Seamless tabbed selection between PayPal & Cards and Zelle Instant Pay',
            '1-Tap Clipboard Copying: Instant copy buttons for Zelle recipient phone (+1 602-419-4720), exact dollar amount, and unique order memo',
            'Zelle Reference Verification: Shippers input bank confirmation / reference code to instantly generate order receipts',
            'Verified Official Live PayPal Gateway: 256-bit SSL encrypted online payment processing with live Client ID',
            'Post-Delivery 6-Digit Handover PIN: Dual-sided confirmation PIN between shipper and carrier with 3-hour escrow protection'
        ]
    },
    {
        'filename': 'PikupNGo_v1.10.apk',
        'source_path': 'PikupNGo_v1.10.apk',
        'version': 'v1.10.0',
        'build': 'Build 10',
        'date': 'November 18, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Verified Official Live PayPal Credentials: Exact OCR character correction (MBXOo / C26IoX / ZUF) verified 100% active against PayPal Live API',
            'Live HTTP 200 SDK Handshake: PayPal Smart Buttons and Card Elements initialize with zero 400 validation errors',
            'Direct Merchant Payouts: All bookings process directly to Prabhuvaram Maddela live business balance with 256-bit SSL encryption',
            'Post-Delivery 6-Digit Handover PIN: Secure deterministic confirmation PIN generated for shipper and verified by driver',
            'Driver Payout 3-Hour Escrow Cooling Period: Automatic funds release with live inspection countdown timer & safety policies',
            'Full Driver Portal Viewport & Scroll Fix: Unconstrained smooth scrolling across all tabs with zero cutoffs'
        ]
    },
    {
        'filename': 'PikupNGo_v1.9.apk',
        'source_path': 'PikupNGo_v1.9.apk',
        'version': 'v1.9.0',
        'build': 'Build 9',
        'date': 'November 18, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Live Production PayPal Integration: Official Live Gateway active with Prabhuvaram Maddela Merchant Live Client ID',
            'Zero Sandbox Fallback: Production mode permanently activated, sandbox alerts and testing bypass completely removed'
        ]
    },
    {
        'filename': 'PikupNGo_v1.8.apk',
        'source_path': 'PikupNGo_v1.8.apk',
        'version': 'v1.8.0',
        'build': 'Build 8',
        'date': 'November 17, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Live Production PayPal Integration: Activated with Prabhuvaram Maddela Merchant Live Client ID',
            'Direct Bank Payouts: Shipper booking payments flow directly to verified live PayPal Business account',
            'Full Multi-Payment Support: Branded PayPal Gold checkout (#FFC439) plus direct Debit/Credit Card processing',
            'Post-Delivery 6-Digit Handover PIN: Secure deterministic confirmation PIN generated for shipper and verified by driver',
            'Driver Payout 3-Hour Escrow Cooling Period: Automatic funds release with live inspection countdown timer & safety policies',
            'Full Driver Portal Viewport & Scroll Fix: Unconstrained smooth scrolling across all tabs with zero cutoffs'
        ]
    },
    {
        'filename': 'PikupNGo_v1.7.apk',
        'source_path': 'PikupNGo_v1.7.apk',
        'version': 'v1.7.0',
        'build': 'Build 7',
        'date': 'October 31, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Post-Delivery 6-Digit Handover PIN: Secure deterministic confirmation PIN generated for shipper and verified by driver',
            'Driver Payout 3-Hour Escrow Cooling Period: Automatic funds release with live inspection countdown timer & safety policies',
            'Full Driver Portal Viewport & Scroll Fix: Eliminated all clipping, unconstrained smooth scrolling across all 3 tabs',
            'Fixed Draft Application Badge Cutoff: Re-engineered status badges with compact wrapping to prevent off-screen overflow',
            'Mobile-Optimized Form Inputs: Stacked layout for License Class & Expiry, full-visibility cards clear of system navigation bars',
            'Full Feature Parity with Web App: Both Angular and Flutter synchronize PIN verification, status updates, and escrow hold'
        ]
    },
    {
        'filename': 'PikupNGo_v1.6.apk',
        'source_path': 'PikupNGo_v1.6.apk',
        'version': 'v1.6.0',
        'build': 'Build 6',
        'date': 'October 31, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Official PayPal Brand Checkout Integration: Branded PayPal Gold button (#FFC439) & Debit/Credit Card checkout',
            'Production Gateway Switcher: Seamless transition from Sandbox to Live mode via centralized PayPalConfig.clientId',
            'Full Payment Receipt Breakdown: Generates official PayPal Transaction IDs (PAYID-...), order refs, and carrier details',
            'Zero-Warning Production Quality: All analyzer warnings and unused variables resolved across the Flutter codebase',
            'Android 11+ Deep-Link & Web Queries: Configured package visibility for secure HTTPS PayPal web view and browser redirection',
            'Synchronized Backend & Web Parity: 100% matched with Angular Web App PayPal checkout flow and API schemas'
        ]
    },
    {
        'filename': 'PikupNGo_v1.5.apk',
        'source_path': 'PikupNGo_v1.5.apk',
        'version': 'v1.5.0',
        'build': 'Build 5',
        'date': 'October 3, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Fixed Driver Portal Mobile Scrolling: Removed fixed-height container and nested scroll constraints for smooth natural scrolling',
            'Full 100% Document Visibility: Resolved bottom scroll cutoff so all uploaded documents (including registration cards) are fully visible',
            'Bidirectional Navigation: Added explicit "Next Step", "Back to Form", and "Review & Submit" actions on every tab',
            'Responsive Status Badges: Wrapped "Draft Application" status badge to prevent edge-of-screen text cutoff on mobile viewports',
            'Mobile-Optimized Form Layouts: Adaptive wrapping for License details, Make/Model/Year, and full-width dropdown options'
        ]
    },
    {
        'filename': 'PikupNGo_v1.4.apk',
        'source_path': 'PikupNGo_v1.4.apk',
        'version': 'v1.4.0',
        'build': 'Build 4',
        'date': 'October 3, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Visual Image Catalog across all 42 household subcategories with complete asset bundling & dynamic dimension auto-fill',
            'Driver Profile Verification Gate: Unapproved driver profiles display "Under Review (Pending Approval)" with amber badge',
            'Enhanced My Shipments Portal: Safe user identifier parsing with direct action triggers for new shipments and carrier load boards',
            'Full Mobile Viewport Alignment: Fixed carrier banner headers, driver bidding rows, Hotshot checkout cards, and query submission forms',
            'Live Android Emulator Verified: Fully tested on Pixel 7 (API 31)'
        ]
    },
    {
        'filename': 'PikupNGo_v1.3.apk',
        'source_path': os.path.join('build', 'app', 'outputs', 'flutter-apk', 'app-release.apk'),
        'version': 'v1.3.0',
        'build': 'Build 3',
        'date': 'October 3, 2026',
        'tag': 'STABLE BUILD',
        'tag_color': '#0EA5E9',  # Sky blue
        'features': [
            'Visual Image Catalog UI with 225+ subcategory photo cards (Beds, Sofas, Refrigerators, Washers, TVs, Treadmills, Antiques, etc.)',
            'Dynamic auto-fill confirmation banners populating dimensions and weight',
            'Standard size presets across all 42 household categories with selection checkmark badges',
            'Dynamic form rebuild keys preserving manual input during programmatic auto-population'
        ]
    },
    {
        'filename': 'PikupNGo_v1.2.apk',
        'source_path': os.path.join('build', 'app', 'outputs', 'flutter-apk', 'app-release.apk'),
        'version': 'v1.2.0',
        'build': 'Build 2',
        'date': 'October 2, 2026',
        'tag': 'PREVIOUS BUILD',
        'tag_color': '#8B5CF6',  # Purple
        'features': [
            'Dedicated Driver Profile & Credential Submission Portal (/driver-profile, /become-a-driver)',
            '3-Tab Driver Management: Self-Submission Form, PDF Document Upload Center, Review & Verification',
            'Category-based document uploads: Driver\'s License, Commercial Insurance COI, Vehicle Registration, and DOT Medical Cards',
            'Review status badges ("Verified" / "Under Review") with completion percentage tracker',
            'Terms of Carrier Service authorization & MVR background check consent'
        ]
    },
    {
        'filename': 'PikupNGo_v1.0.apk',
        'source_path': 'PikupNGo_v1.0.apk',
        'version': 'v1.0.0',
        'build': 'Build 1',
        'date': 'October 1, 2026',
        'tag': 'INITIAL MILESTONE',
        'tag_color': '#64748B',  # Slate gray
        'features': [
            'Core shipment booking flow with Google Places address autocomplete',
            'Unified Calendar Date Range Picker overlay',
            'Shipment details & tracking screen (/shipment-detail) with horizontal stepper',
            'Hotshot carrier instant checkout and cargo protection plans ($0 Standard / $35 Premium)',
            'Carrier load board with live route filtering and instant bidding',
            'Official Pikup N Go Brand Launcher Icon across all Android densities'
        ]
    }
]

def generate_html_portal(uploaded_items):
    cards_html = ""
    for item in uploaded_items:
        features_list = "".join([f"<li>{f}</li>" for f in item.get('features', [])])
        apk_url = f"{BASE_URL}/{item['filename']}"
        size_mb = item.get('size_mb', '35.0')

        cards_html += f"""
        <div class="version-card">
          <div class="card-header">
            <div class="version-badge-group">
              <span class="version-name">{item['version']}</span>
              <span class="build-tag">{item['build']}</span>
              <span class="status-tag" style="background: {item['tag_color']}22; color: {item['tag_color']}; border: 1px solid {item['tag_color']}66;">
                {item['tag']}
              </span>
            </div>
            <div class="meta-info">
              <span>📅 {item['date']}</span> • <span>💾 {size_mb} MB</span>
            </div>
          </div>

          <div class="card-body">
            <h4>Highlights in this build:</h4>
            <ul class="feature-list">
              {features_list}
            </ul>
          </div>

          <div class="card-footer">
            <a href="{apk_url}" class="download-btn" download>
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                <polyline points="7 10 12 15 17 10"></polyline>
                <line x1="12" y1="15" x2="12" y2="3"></line>
              </svg>
              <span>Download APK ({size_mb} MB)</span>
            </a>
            <button class="qr-btn" onclick="toggleQR('{item['filename']}', '{apk_url}')">
              📱 Scan QR
            </button>
          </div>

          <div id="qr-box-{item['filename'].replace('.', '_')}" class="qr-container" style="display: none;">
            <p>Scan with your Android camera to download directly:</p>
            <img src="https://api.qrserver.com/v1/create-qr-code/?size=180x180&data={apk_url}" alt="QR Code for {item['version']}" class="qr-image"/>
            <div class="qr-link">{apk_url}</div>
          </div>
        </div>
        """

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Pikup N Go — Android Releases & APK Portal</title>
  <link rel="icon" type="image/png" href="app_icon.png">
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
    
    * {{
      box-sizing: border-box;
      margin: 0;
      padding: 0;
    }}

    body {{
      font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
      background-color: #080C14;
      color: #F1F5F9;
      line-height: 1.6;
      padding: 32px 16px;
      min-height: 100vh;
    }}

    .container {{
      max-width: 780px;
      margin: 0 auto;
    }}

    .portal-header {{
      text-align: center;
      margin-bottom: 36px;
      padding: 28px 24px;
      background: linear-gradient(135deg, rgba(37, 99, 235, 0.12) 0%, rgba(17, 23, 38, 0.7) 100%);
      border: 1px solid rgba(37, 99, 235, 0.35);
      border-radius: 20px;
      backdrop-filter: blur(12px);
    }}

    .logo-container {{
      margin-bottom: 14px;
    }}

    .logo-img {{
      max-height: 64px;
      max-width: 240px;
      object-fit: contain;
      filter: drop-shadow(0 4px 16px rgba(37, 99, 235, 0.3));
    }}

    h1 {{
      font-size: 26px;
      font-weight: 800;
      color: #F8FAFC;
      letter-spacing: 0.5px;
    }}

    .subtitle {{
      color: #94A3B8;
      font-size: 14px;
      margin-top: 4px;
    }}

    .live-indicator {{
      display: inline-flex;
      align-items: center;
      gap: 6px;
      margin-top: 14px;
      padding: 5px 14px;
      background: rgba(16, 185, 129, 0.12);
      border: 1px solid rgba(16, 185, 129, 0.4);
      border-radius: 12px;
      font-size: 11px;
      font-weight: 700;
      color: #10B981;
    }}

    .live-dot {{
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #10B981;
      box-shadow: 0 0 8px #10B981;
    }}

    .version-card {{
      background: #111726;
      border: 1px solid rgba(255, 255, 255, 0.08);
      border-radius: 18px;
      padding: 24px;
      margin-bottom: 24px;
      box-shadow: 0 8px 24px rgba(0, 0, 0, 0.4);
      transition: transform 0.2s ease, border-color 0.2s ease;
    }}

    .version-card:hover {{
      border-color: rgba(37, 99, 235, 0.5);
      transform: translateY(-2px);
    }}

    .card-header {{
      display: flex;
      justify-content: space-between;
      align-items: center;
      flex-wrap: wrap;
      gap: 12px;
      padding-bottom: 16px;
      border-bottom: 1px solid rgba(255, 255, 255, 0.08);
    }}

    .version-badge-group {{
      display: flex;
      align-items: center;
      gap: 10px;
      flex-wrap: wrap;
    }}

    .version-name {{
      font-size: 20px;
      font-weight: 800;
      color: #FFFFFF;
    }}

    .build-tag {{
      background: #1E293B;
      color: #94A3B8;
      font-size: 12px;
      font-weight: 600;
      padding: 3px 8px;
      border-radius: 6px;
    }}

    .status-tag {{
      font-size: 11px;
      font-weight: 800;
      padding: 3px 10px;
      border-radius: 8px;
      letter-spacing: 0.5px;
    }}

    .meta-info {{
      font-size: 12px;
      color: #64748B;
    }}

    .card-body {{
      padding: 16px 0;
    }}

    .card-body h4 {{
      font-size: 13px;
      text-transform: uppercase;
      letter-spacing: 1px;
      color: #60A5FA;
      margin-bottom: 10px;
      font-weight: 700;
    }}

    .feature-list {{
      list-style-type: none;
      padding-left: 0;
    }}

    .feature-list li {{
      position: relative;
      padding-left: 20px;
      margin-bottom: 8px;
      font-size: 13.5px;
      color: #CBD5E1;
      line-height: 1.5;
    }}

    .feature-list li::before {{
      content: "✓";
      position: absolute;
      left: 0;
      color: #10B981;
      font-weight: bold;
    }}

    .card-footer {{
      display: flex;
      align-items: center;
      gap: 12px;
      padding-top: 16px;
      border-top: 1px solid rgba(255, 255, 255, 0.08);
      flex-wrap: wrap;
    }}

    .download-btn {{
      display: inline-flex;
      align-items: center;
      gap: 8px;
      background: #2563EB;
      color: #FFFFFF;
      text-decoration: none;
      font-weight: 700;
      font-size: 14px;
      padding: 12px 22px;
      border-radius: 12px;
      transition: background 0.2s, transform 0.1s;
      box-shadow: 0 4px 14px rgba(37, 99, 235, 0.35);
    }}

    .download-btn:hover {{
      background: #1D4ED8;
      transform: translateY(-1px);
    }}

    .qr-btn {{
      background: #1E293B;
      color: #CBD5E1;
      border: 1px solid rgba(255, 255, 255, 0.12);
      font-size: 13px;
      font-weight: 600;
      padding: 12px 18px;
      border-radius: 12px;
      cursor: pointer;
      transition: background 0.2s;
    }}

    .qr-btn:hover {{
      background: #334155;
    }}

    .qr-container {{
      margin-top: 18px;
      padding: 20px;
      background: #0B0F19;
      border: 1px solid rgba(255, 255, 255, 0.1);
      border-radius: 14px;
      text-align: center;
    }}

    .qr-container p {{
      font-size: 12.5px;
      color: #94A3B8;
      margin-bottom: 12px;
    }}

    .qr-image {{
      border: 6px solid #FFFFFF;
      border-radius: 10px;
      max-width: 180px;
    }}

    .qr-link {{
      margin-top: 8px;
      font-size: 10.5px;
      color: #64748B;
      word-break: break-all;
    }}

    .install-guide {{
      margin-top: 36px;
      background: #0F172A;
      border: 1px solid #1E293B;
      border-radius: 16px;
      padding: 22px 24px;
    }}

    .install-guide h3 {{
      font-size: 15px;
      color: #F8FAFC;
      margin-bottom: 12px;
      display: flex;
      align-items: center;
      gap: 8px;
    }}

    .guide-steps {{
      font-size: 13px;
      color: #94A3B8;
      line-height: 1.8;
      padding-left: 20px;
    }}

    .guide-steps strong {{
      color: #F1F5F9;
    }}

    .footer {{
      text-align: center;
      margin-top: 40px;
      padding: 20px;
      color: #475569;
      font-size: 12px;
      border-top: 1px solid #1E293B;
    }}

    @media (max-width: 600px) {{
      .card-header {{
        flex-direction: column;
        align-items: flex-start;
      }}
      .download-btn {{
        width: 100%;
        justify-content: center;
      }}
      .qr-btn {{
        width: 100%;
      }}
    }}
  </style>
  <script>
    function toggleQR(filename, url) {{
      var safeId = 'qr-box-' + filename.replace(/\\./g, '_');
      var el = document.getElementById(safeId);
      if (el.style.display === 'none' || el.style.display === '') {{
        el.style.display = 'block';
      }} else {{
        el.style.display = 'none';
      }}
    }}
  </script>
</head>
<body>
  <div class="container">

    <div class="portal-header">
      <div class="logo-container">
        <img src="app_icon.png" alt="Pikup N Go Logo" class="logo-img">
      </div>
      <h1>Pikup N Go — Mobile App Portal</h1>
      <p class="subtitle">Phoenix Delivery & Freight Marketplace • Direct Carrier APK Installation</p>
      <div class="live-indicator">
        <span class="live-dot"></span>
        AWS S3 CLOUD DEPLOYED & ACTIVE
      </div>
    </div>

    {cards_html}

    <div class="install-guide">
      <h3>
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#60A5FA" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="12" cy="12" r="10"></circle>
          <line x1="12" y1="16" x2="12" y2="12"></line>
          <line x1="12" y1="8" x2="12.01" y2="8"></line>
        </svg>
        How to Install on Android:
      </h3>
      <ol class="guide-steps">
        <li>Tap the <strong>Download APK</strong> button above directly on your Android device (or scan the QR code).</li>
        <li>If prompted with <em>"File might be harmful"</em>, tap <strong>Download anyway</strong> (this is standard for direct APK downloads outside Google Play).</li>
        <li>When download finishes, tap <strong>Open</strong> or find the APK in your <strong>Downloads</strong> folder.</li>
        <li>If your device asks permission to install from this browser/app, enable <strong>Allow from this source</strong>.</li>
        <li>Tap <strong>Install</strong>, and launch <strong>Pikup N Go</strong> with complete brand icons!</li>
      </ol>
    </div>

    <div class="footer">
      <p>© {datetime.now().year} Pikup N Go • Phoenix, Arizona</p>
      <p style="margin-top: 4px;">Direct Cloud Storage on Amazon S3 (US-East-1)</p>
    </div>
  </div>
</body>
</html>"""
    return html

def deploy_to_s3():
    print(f"Connecting to AWS S3 using profile '{AWS_PROFILE}'...")
    session = boto3.Session(profile_name=AWS_PROFILE)
    s3 = session.client('s3')

    base_dir = r"C:\RatnaPrakash-Applications\RQ APPS\PickUP-FlutterApp"
    uploaded = []

    # 1. Upload App Icon & Logo assets
    for img_name in ["app_icon.png", "logo.png"]:
        img_path = os.path.join(base_dir, "assets", "images", img_name)
        if os.path.exists(img_path):
            img_s3_key = f"{S3_FOLDER}/{img_name}"
            print(f"Uploading image -> s3://{BUCKET_NAME}/{img_s3_key} ...")
            s3.upload_file(
                img_path,
                BUCKET_NAME,
                img_s3_key,
                ExtraArgs={'ContentType': 'image/png'}
            )
            print(f"  ✓ Uploaded {img_name} successfully!")

    # 2. Upload APKs
    for item in APK_FILES:
        filename = item['filename']
        source_rel = item['source_path']
        local_path = os.path.join(base_dir, source_rel)
        s3_key = f"{S3_FOLDER}/{filename}"

        # If not latest release, use existing S3 file to avoid re-uploading hundreds of MBs
        if item.get('tag') != 'LATEST RELEASE':
            try:
                head = s3.head_object(Bucket=BUCKET_NAME, Key=s3_key)
                size_mb = f"{head['ContentLength'] / (1024 * 1024):.1f}"
                item['size_mb'] = size_mb
                print(f"  ✓ Using existing file on S3: {filename} ({size_mb} MB)")
                uploaded.append(item)
                continue
            except Exception as e:
                print(f"  Notice: Checking local for {filename}...")

        if not os.path.exists(local_path):
            try:
                head = s3.head_object(Bucket=BUCKET_NAME, Key=s3_key)
                size_mb = f"{head['ContentLength'] / (1024 * 1024):.1f}"
                item['size_mb'] = size_mb
                print(f"  ✓ Using existing file on S3: {filename} ({size_mb} MB)")
                uploaded.append(item)
            except Exception as e:
                print(f"⚠️ Warning: File '{filename}' not found locally or on S3: {e}")
            continue

        file_size = os.path.getsize(local_path)
        size_mb = f"{file_size / (1024 * 1024):.1f}"
        item['size_mb'] = size_mb

        # Also copy to root directory for easy access
        root_apk_copy = os.path.join(base_dir, filename)
        try:
            import shutil
            shutil.copy2(local_path, root_apk_copy)
            print(f"  ✓ Saved local copy -> {root_apk_copy}")
        except Exception as e:
            print(f"  Notice: {e}")

        s3_key = f"{S3_FOLDER}/{filename}"
        print(f"Uploading {filename} ({size_mb} MB) -> s3://{BUCKET_NAME}/{s3_key} ...")

        extra_args = {
            'ContentType': 'application/vnd.android.package-archive',
            'ContentDisposition': f'attachment; filename="{filename}"'
        }

        s3.upload_file(local_path, BUCKET_NAME, s3_key, ExtraArgs=extra_args)
        print(f"  ✓ Uploaded: {filename}")
        uploaded.append(item)

    # 3. Generate and upload index.html
    print("\nGenerating single-page download portal (index.html)...")
    html_content = generate_html_portal(uploaded)
    html_file_path = os.path.join(base_dir, "apk_download_portal.html")
    with open(html_file_path, "w", encoding="utf-8") as f:
        f.write(html_content)

    portal_s3_key = f"{S3_FOLDER}/index.html"
    print(f"Uploading portal -> s3://{BUCKET_NAME}/{portal_s3_key} ...")
    s3.upload_file(
        html_file_path,
        BUCKET_NAME,
        portal_s3_key,
        ExtraArgs={'ContentType': 'text/html; charset=utf-8'}
    )
    print("  ✓ Uploaded index.html successfully!")

    portal_url = f"{BASE_URL}/index.html"
    print("\n" + "=" * 80)
    print("  🎉 DEPLOYMENT COMPLETE — YOUR S3 SINGLE-PAGE APK PORTAL IS LIVE!")
    print("=" * 80)
    print(f"  Public Web Portal URL: {portal_url}")
    print("  You and anyone else can open this URL on ANY mobile phone, tablet, or PC.")
    print("  No special app needed! Direct 1-tap download and scan-to-install QR codes.")
    print("=" * 80 + "\n")

if __name__ == '__main__':
    deploy_to_s3()
