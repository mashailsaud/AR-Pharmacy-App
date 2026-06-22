# AR for Pharmacies 💊

An iOS SwiftUI app that scans dietary supplement labels using the camera and evaluates safety based on user profile.

## Features
- 📷 Live camera scanning with Apple Vision OCR
- 🔍 Automatic supplement label recognition
- 👤 User profile selection (Adult, Child, Pregnant)
- ⚖️ Safety evaluation engine
- 📊 Safety score and summary

## Supplements Supported
Vitamin C, Vitamin A, Vitamin B12, Vitamin D3, Vitamin E, Vitamin K, Zinc, Magnesium, Iron, Omega-3, Calcium, Folic Acid

## Requirements
- iOS 17.0+
- Xcode 15+
- iPhone with camera

## How to Run
1. Clone this repo
2. Open `ARForPharmacies.xcodeproj` in Xcode
3. Select your iPhone as the target device
4. Build and run (Cmd + R)

## Permissions
The app requires camera access to scan supplement labels.

## Tech Stack
- SwiftUI
- AVFoundation (Camera)
- Vision Framework (OCR)
- UIKit (Camera controller)

## Bundle ID
`com.saaddoukali.ARPharmacyAdvisor`
