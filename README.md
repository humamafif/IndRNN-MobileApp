# IndRNN Mobile - BRIS Stock Price Prediction 📈

IndRNN Mobile is a Flutter-based mobile application designed to predict the stock price movements of **PT Bank Syariah Indonesia Tbk. (BRIS)** using the **[Independently Recurrent Neural Network (IndRNN)](https://github.com/humamafif/IndRNN-experiment)** architecture.

## 🚀 Overview

This project provides a real-time dashboard for monitoring BRIS stock performance and offers automated predictions for the next trading day. It leverages a backend powered by IndRNN to process historical price data and generate accurate trend forecasts.

## ✨ Key Features

- **Real-time Monitoring**: Track the current price, high, low, and opening price of BRIS.
- **Advanced Forecasting**: Daily predictions (Direction: UP/DOWN) with estimated target prices and percentage changes.
- **Interactive Charts**: Visual representation of historical OHLC (Open, High, Low, Close) data using Candlestick charts.
- **Prediction History**: View a detailed history of past predictions and their accuracy.
- **Manual Trigger**: Ability to manually trigger a fresh prediction from the backend.
- **Responsive UI**: Clean, modern interface built with Material 3 design principles.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: [GetX](https://pub.dev/packages/get)
- **Networking**: [Dio](https://pub.dev/packages/dio)
- **Data Visualization**: [FL Chart](https://pub.dev/packages/fl_chart)
- **Model**: Independently Recurrent Neural Network (IndRNN)
- **Formatting**: [Intl](https://pub.dev/packages/intl) for Currency (IDR) and Date formatting.

## 📁 Project Structure

```text
lib/
├── app/
│   ├── core/           # Constants and shared utilities
│   ├── data/           # Models and API Services
│   ├── modules/        # Feature-based modules (GetX Pattern)
│   │   └── prediction/ # Prediction module (UI + Controller + Binding)
│   ├── routes/         # Route definitions and navigation
│   └── shared/         # Shared widgets and components
└── main.dart           # Application entry point
```

## ⚙️ Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extension
- An active backend server running the IndRNN prediction API

### Installation

1. **Clone the repository**:

   ```bash
   git clone https://github.com/your-username/indrnn_mobile.git
   cd indrnn_mobile
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Configure API Endpoint**:
   Open `lib/app/core/constants/app_constants.dart` and update the `baseUrl` to point to your backend server.

4. **Run the application**:
   ```bash
   flutter run
   ```

---

**Developed by [humamafif](https://github.com/humamafif)**
