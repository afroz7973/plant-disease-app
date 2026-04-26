import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';


const Map<String, String> diseaseTreatments = {
  'Apple___Apple_scab':
      'Apply fungicides like captan or myclobutanil. Remove infected leaves.',
  'Apple___Black_rot':
      'Prune infected branches. Apply copper-based fungicides.',
  'Apple___Cedar_apple_rust':
      'Apply preventive fungicides in spring. Remove nearby cedar trees.',
  'Apple___healthy': 'No treatment needed. Plant is healthy!',
  'Blueberry___healthy': 'No treatment needed. Plant is healthy!',
  'Cherry_(including_sour)___Powdery_mildew':
      'Apply sulfur-based fungicides. Improve air circulation.',
  'Cherry_(including_sour)___healthy': 'No treatment needed. Plant is healthy!',
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot':
      'Apply strobilurin fungicides. Rotate crops annually.',
  'Corn_(maize)___Common_rust_':
      'Apply fungicides early. Plant rust-resistant varieties.',
  'Corn_(maize)___Northern_Leaf_Blight':
      'Apply fungicides at early stages. Use resistant hybrids.',
  'Corn_(maize)___healthy': 'No treatment needed. Plant is healthy!',
  'Grape___Black_rot':
      'Apply mancozeb or myclobutanil. Remove mummified fruits.',
  'Grape___Esca_(Black_Measles)':
      'Remove infected wood. Apply fungicides preventively.',
  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)':
      'Apply copper fungicides. Remove infected leaves.',
  'Grape___healthy': 'No treatment needed. Plant is healthy!',
  'Orange___Haunglongbing_(Citrus_greening)':
      'No cure available. Remove infected trees to prevent spread.',
  'Peach___Bacterial_spot': 'Apply copper sprays. Use resistant varieties.',
  'Peach___healthy': 'No treatment needed. Plant is healthy!',
  'Pepper,_bell___Bacterial_spot':
      'Apply copper-based bactericides. Avoid overhead irrigation.',
  'Pepper,_bell___healthy': 'No treatment needed. Plant is healthy!',
  'Potato___Early_blight':
      'Apply chlorothalonil or mancozeb. Remove infected leaves.',
  'Potato___Late_blight':
      'Apply copper fungicides immediately. Destroy infected plants.',
  'Potato___healthy': 'No treatment needed. Plant is healthy!',
  'Raspberry___healthy': 'No treatment needed. Plant is healthy!',
  'Soybean___healthy': 'No treatment needed. Plant is healthy!',
  'Squash___Powdery_mildew':
      'Apply neem oil or sulfur fungicides. Improve air circulation.',
  'Strawberry___Leaf_scorch':
      'Apply fungicides. Remove infected leaves. Avoid wet foliage.',
  'Strawberry___healthy': 'No treatment needed. Plant is healthy!',
  'Tomato___Bacterial_spot':
      'Apply copper bactericides. Use disease-free seeds.',
  'Tomato___Early_blight':
      'Apply chlorothalonil. Remove lower infected leaves.',
  'Tomato___Late_blight':
      'Apply copper fungicides immediately. Remove infected plants.',
  'Tomato___Leaf_Mold':
      'Improve ventilation. Apply fungicides like chlorothalonil.',
  'Tomato___Septoria_leaf_spot':
      'Apply fungicides. Remove infected leaves. Avoid wetting foliage.',
  'Tomato___Spider_mites Two-spotted_spider_mite':
      'Apply miticides or neem oil. Increase humidity.',
  'Tomato___Target_Spot': 'Apply fungicides. Remove infected plant debris.',
  'Tomato___Tomato_Yellow_Leaf_Curl_Virus':
      'No cure. Remove infected plants. Control whiteflies.',
  'Tomato___Tomato_mosaic_virus':
      'No cure. Remove infected plants. Disinfect tools.',
  'Tomato___healthy': 'No treatment needed. Plant is healthy!',
};
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Disease Detector',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 74, 122, 76)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _image;
  String _disease = '';
  String _confidence = '';
  bool _loading = false;

  final picker = ImagePicker();

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile == null) return;

    setState(() {
      _image = File(pickedFile.path);
      _disease = '';
      _confidence = '';
    });

    await analyzeImage(_image!);
  }

  Future<void> analyzeImage(File image) async {
    setState(() => _loading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.0.2.2:5000/predict'),
      );
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var result = json.decode(responseData);

      setState(() {
        _disease = result['disease'];
        _confidence = result['confidence'].toString();
      });
    } catch (e) {
      setState(() => _disease = 'Error: Could not connect to server');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Disease Detector'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _image != null
                ? Image.file(_image!, height: 250)
                : Container(
                  height: 250,
                  color: Colors.grey[200],
                  child: const Center(child: Text('No image selected')),
                ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('Gallery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            if (_disease.isNotEmpty) ...[
  Text('Disease:', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
  const SizedBox(height: 5),
  Text(_disease.replaceAll('___', ' - ').replaceAll('_', ' '),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
  const SizedBox(height: 10),
  Text('Confidence: $_confidence%',
      style: const TextStyle(fontSize: 16, color: Colors.green)),
  const SizedBox(height: 20),
  Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.green[50],
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.green),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recommended Treatment:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
        const SizedBox(height: 8),
        Text(diseaseTreatments[_disease] ?? 'No treatment data available.',
            style: const TextStyle(fontSize: 15)),
      ],
    ),
  ),
],
              const SizedBox(height: 5),
              Text(
                _disease,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Confidence: $_confidence%',
                style: const TextStyle(fontSize: 16, color: Colors.green),
              ),
            ],
        ),
      ),
    );
  }
}
