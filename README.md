# MathSnap AI 📐

**MathSnap AI** is an AI-powered Flutter application that recognizes handwritten mathematical expressions from images, converts them into LaTeX, and solves or simplifies supported mathematical expressions.

The application integrates a pretrained **Mini-CoMER** recognition model through a FastAPI backend and uses **SymPy** for mathematical processing.

The goal is to make handwritten mathematics easier to digitize, understand, and work with.

---

## 🎥 Demo

Watch MathSnap AI in action:

[▶️ Watch the Demo Video](https://github.com/user-attachments/assets/6af7f11c-5cdc-44c4-b8af-a99b766db34b)

---

##  Features

- **Handwritten Equation Recognition:** Capture or select an image containing a handwritten mathematical expression.
- **AI-Powered Recognition:** Uses the pretrained Mini-CoMER model to recognize mathematical expressions.
- **LaTeX Conversion:** Converts recognized handwriting into LaTeX notation.
- **Equation Preview:** Displays the recognized mathematical expression.
- **Editable Results:** Allows users to review and edit the recognized expression before solving.
- **Equation Solving:** Solves supported mathematical equations using SymPy.
- **Expression Simplification:** Simplifies supported mathematical expressions and returns their results.
- **REST API Integration:** Communicates with the Python backend using Dio.
- **State Management:** Uses Cubit / BLoC to manage the recognition and solving workflow.

---

## 📱 Application Workflow

The application follows this workflow:

1. The user captures an image or selects one from the gallery.
2. Flutter sends the image to the FastAPI backend.
3. The backend preprocesses the image.
4. The pretrained Mini-CoMER model analyzes the handwriting.
5. The model generates a LaTeX representation.
6. The recognized expression is returned to the Flutter application.
7. The user can review or edit the recognized expression.
8. Flutter sends the expression to the solving endpoint.
9. SymPy processes the expression and returns the result.
10. The application displays the mathematical result.

---

## 🧠 AI Recognition Model

MathSnap AI integrates the pretrained **Mini-CoMER** model from the original project:

**Original Repository:**  
https://github.com/Reriiii/MathSnap-AI

Mini-CoMER is a compact neural architecture for Handwritten Mathematical Expression Recognition (HMER).

### Model Architecture

The model uses an encoder-decoder architecture consisting of:

- **DenseNet Encoder:** Extracts visual features from handwritten mathematical expressions.
- **Transformer Decoder:** Generates mathematical tokens based on the extracted features.
- **Attention Refinement Module (ARM):** Refines attention coverage to improve the recognition of mathematical structures.

### Model Details

| Component | Configuration |
|---|---|
| Architecture | Mini-CoMER |
| Encoder | DenseNet |
| Decoder | Transformer |
| Attention | ARM |
| Parameters | Approximately 6.39M |
| Framework | PyTorch |
| Vocabulary | 114 tokens |

### Dataset

According to the original repository, the model was trained and evaluated using CROHME handwritten mathematical expression datasets.

- CROHME 2013
- CROHME 2014
- CROHME 2016
- CROHME 2019

**Important:** The pretrained model, its architecture, and its original training work are credited to the original repository contributors. This Flutter project focuses on integrating the recognition system into a mobile application and extending its functionality.

---

## 🧮 Mathematical Processing

MathSnap AI uses **SymPy**, a Python symbolic mathematics library, to process recognized mathematical expressions.

The backend provides two main types of mathematical processing:

### Equation Solving

Supported equations are parsed and passed to SymPy to calculate their symbolic solutions.

### Expression Simplification

Supported mathematical expressions are simplified, with the backend returning the simplified result and its LaTeX representation.

For numerical expressions, the backend can also return a numerical result.

**Note:** The ability to solve an expression depends on whether the recognized LaTeX is supported by the parser and SymPy. Not every mathematical expression is guaranteed to be recognized or solved correctly.

---

## 🏗️ System Architecture

MathSnap AI consists of two main parts:

### 1. Flutter Mobile Application

The mobile application is responsible for:

- Image selection and input.
- Sending recognition requests.
- Displaying recognized LaTeX expressions.
- Allowing expression review and editing.
- Sending mathematical solving requests.
- Displaying the returned results.

**Technologies:**

- Flutter
- Dart
- flutter_bloc (Cubit)
- Dio

### 2. Python Backend

The backend handles image recognition and mathematical processing.

**Technologies:**

- Python
- FastAPI
- Uvicorn
- PyTorch
- OpenCV
- NumPy
- Pillow
- SymPy
- ANTLR4 Python Runtime

---

## 🔌 API Reference

The application communicates with the backend through REST API endpoints.

### GET `/health`

Checks whether the backend and recognition model are available.

Example response:

```json
{
  "status": "ok",
  "device": "cuda",
  "vocab_size": 114,
  "model_params": 6389554
}
```

### POST `/predict`

Recognizes a handwritten mathematical expression from an uploaded image.

**Request:**

- Content-Type: `multipart/form-data`
- Field: `file`
- Value: Image file

Example response:

```json
{
  "latex": "x ^ { 2 } + y ^ { 2 } = r ^ { 2 }"
}
```

### POST `/solve`

Processes a mathematical expression using SymPy.

**Request:**

```json
{
  "latex": "x^2 - 4 = 0"
}
```

Example response for an equation:

```json
{
  "success": true,
  "type": "equation",
  "input": "x^2 - 4 = 0",
  "result": [
    {
      "x": "-2"
    },
    {
      "x": "2"
    }
  ],
  "message": "Equation solved successfully."
}
```

The actual response depends on the submitted expression.

---

## 🛠️ Getting Started

Follow these steps to run the application locally.

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Python 3.11
- Git

A physical Android device or Android emulator is required to run the mobile application.

### 1. Clone the Flutter Repository

```bash
git clone YOUR_FLUTTER_REPOSITORY_URL
cd mathsnap_ai
```

Replace `YOUR_FLUTTER_REPOSITORY_URL` with your actual GitHub repository URL.

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure the Backend

Make sure the Python backend is available and that the required model checkpoint and vocabulary files are present.

Install the backend dependencies:

```bash
pip install -r requirements.txt
```

If the solver dependencies are not already included in the requirements file, install:

```bash
pip install sympy antlr4-python3-runtime==4.11.1
```

### 4. Start the FastAPI Server

Run the backend from its project root:

```bash
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000
```

The backend will be available at:

```text
http://localhost:8000
```

You can access the interactive API documentation at:

```text
http://localhost:8000/docs
```

### 5. Configure the API URL

The Flutter application uses a configurable API base URL.

For a physical Android device, use your computer's local network IPv4 address instead of `localhost`.

Run the application with:

```bash
flutter run --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:8000
```

Replace `YOUR_LOCAL_IP` with your computer's actual IPv4 address.

**Important:**

- The computer and Android device must be connected to the same network.
- Make sure the backend is running.
- Allow incoming connections on port `8000` through your firewall if necessary.
- Use the deployed HTTPS backend URL when connecting to a production server.

---

## 📂 Project Structure

The Flutter application follows a layered architecture that separates data handling, business logic, and presentation.

```text
lib/
├── core/
│   └── constants/
│       └── app_colors.dart
│
├── features/
│   └── recognition/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── recognition_remote_data_source.dart
│       │   │   └── math_solver_remote_data_source.dart
│       │   │
│       │   └── repositories/
│       │       ├── recognition_repository_impl.dart
│       │       └── math_solver_repository_impl.dart
│       │
│       ├── domain/
│       │   └── usecases/
│       │       ├── recognize_equation.dart
│       │       └── solve_equation.dart
│       │
│       └── presentation/
│           ├── cubit/
│           │   ├── recognition_cubit.dart
│           │   └── recognition_state.dart
│           │
│           ├── pages/
│           │   └── home_page.dart
│           │
│           └── widgets/
│               ├── action_button.dart
│               └── equation_result_card.dart
│
└── main.dart
```

The backend is maintained separately and provides the recognition and mathematical processing endpoints.

---

## 🔧 Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Application programming language |
| Cubit / BLoC | State management |
| Dio | HTTP communication |
| Python | Backend development |
| FastAPI | REST API |
| PyTorch | AI model inference |
| Mini-CoMER | Handwritten equation recognition |
| DenseNet | Visual feature extraction |
| Transformer | Mathematical token generation |
| OpenCV | Image preprocessing |
| NumPy | Numerical operations |
| SymPy | Symbolic mathematics |
| ANTLR4 | LaTeX parsing dependency |

---

## 📚 References & Credits

This project uses and builds upon the following technologies and research:

### Original AI Model

Reriiii — MathSnap AI  
https://github.com/Reriiii/MathSnap-AI

### CoMER Research Paper

Zhao, W., Gao, L., Yan, Z., Peng, S., Du, L., & Zhang, Z. (2022).

*CoMER: Modeling Coverage for Transformer-based Handwritten Mathematical Expression Recognition.*

ECCV 2022.

https://arxiv.org/abs/2207.04410

### Other Technologies

- Flutter: https://flutter.dev
- FastAPI: https://fastapi.tiangolo.com
- PyTorch: https://pytorch.org
- SymPy: https://www.sympy.org
- Dio: https://pub.dev/packages/dio
- flutter_bloc: https://pub.dev/packages/flutter_bloc
- OpenCV: https://opencv.org

---

## 🚀 Future Improvements

- Improve recognition accuracy for complex handwritten expressions.
- Support a wider range of mathematical notation.
- Improve error handling for invalid or unsupported LaTeX.
- Add more mathematical operations and functions.
- Enhance the equation editing experience.
- Add detailed, step-by-step mathematical explanations.
- Support cloud-based backend deployment.

---

## 👩‍💻 Project Development

MathSnap AI demonstrates the integration of AI-powered handwriting recognition into a Flutter mobile application.

The implementation includes mobile application development, API integration, state management, and symbolic mathematical processing.

**Original model and architecture:** Credited to the contributors of the original MathSnap AI repository.

---

**Built with Flutter, Python, Mini-CoMER, FastAPI, and SymPy.**