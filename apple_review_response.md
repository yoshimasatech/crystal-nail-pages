# Apple Review Response - Guideline 2.1

## 1. Screen Recording
A screen recording captured on a physical iPhone is attached, demonstrating the full user flow including app launch, URL writing, phone number writing, and NFC tag reading.

## 2. App Purpose
TapLink is a simple NFC utility app that allows users to read and write NDEF data on NFC tags. It solves the problem of programming NFC tags without requiring a computer or specialized equipment. Users can write URLs or phone numbers to NFC tags directly from their iPhone, and read existing NFC tag data. The intended audience is businesses and individuals who use NFC tags for contactless information sharing (e.g., business cards, product links, quick-dial tags).

## 3. Instructions for Reviewing
- No account or login is required. All features are immediately accessible upon launch.
- The home screen presents three options: "URL書き込み" (Write URL), "電話番号書き込み" (Write Phone Number), and "読み取り" (Read).
- To test URL writing: Select "URL書き込み", enter a URL (e.g., https://example.com), tap "書き込み開始", then hold an NFC tag near the top of the iPhone.
- To test phone writing: Select "電話番号書き込み", enter a phone number (e.g., +81-90-1234-5678), tap "書き込み開始", then hold an NFC tag near the top of the iPhone.
- To test reading: Select "読み取り", tap "読み取り開始", then hold an NFC tag near the top of the iPhone.
- Note: A physical NFC tag (NDEF-formatted) is required for testing. NFC functionality cannot be tested in a simulator.

## 4. External Services
This app does not use any external services, APIs, backend servers, analytics platforms, authentication services, payment processors, or AI services. All functionality is performed locally on the device using the built-in NFC hardware.

## 5. Regional Differences
The app functions consistently across all regions. The user interface is in Japanese, but the core NFC read/write functionality works identically worldwide. There are no region-specific features, content restrictions, or differences.

## 6. Regulated Industry
This app does not operate in a regulated industry. It is a general-purpose NFC utility tool that reads and writes standard NDEF data to NFC tags. No special licenses or credentials are required.
