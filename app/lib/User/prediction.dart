import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AudioPredictionPage extends StatefulWidget {
  const AudioPredictionPage({Key? key}) : super(key: key);

  @override
  State<AudioPredictionPage> createState() => _AudioPredictionPageState();
}

class _AudioPredictionPageState extends State<AudioPredictionPage> {
  File? audioFile;
  bool isLoading = false;
  String resultMsg = "";
  String baseUrl = "";

  @override
  void initState() {
    super.initState();
    loadUrl();
  }

  Future<void> loadUrl() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      baseUrl = pref.getString("url") ?? "";
    });
  }

  Future<void> pickAudio() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() {
        audioFile = File(result.files.single.path!);
        resultMsg = "";
      });
    }
  }

  Future<void> sendAudio() async {
    if (audioFile == null || baseUrl.isEmpty) {
      showError("Audio source or server URL missing");
      return;
    }

    setState(() => isLoading = true);
    var uri = Uri.parse("$baseUrl/myapp/check_audio/");
    var request = http.MultipartRequest("POST", uri);
    request.files.add(await http.MultipartFile.fromPath("file", audioFile!.path));

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final data = json.decode(responseBody);

        if (data["status"] == "success") {
          String classIndex = data["result"];

          setState(() => resultMsg = classIndex ?? "UNKNOWN SIGNAL");
        } else {
          showError(data["msg"] ?? "Analysis failed");
        }
      }
    } catch (e) {
      showError("Connection Error");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          // Dark Blur Layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(color: Colors.black.withOpacity(0.8)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildWaveformIcon(),
                        const SizedBox(height: 30),
                        _buildFilePickerCard(),
                        const SizedBox(height: 40),
                        if (resultMsg.isNotEmpty) _buildResultDisplay(),
                      ],
                    ),
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          ),
          const Text(
            "SONIC DIAGNOSTICS",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveformIcon() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Center(
        child: Icon(
          Icons.graphic_eq,
          size: 80,
          color: isLoading ? Colors.orangeAccent : Colors.cyanAccent.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildFilePickerCard() {
    return GestureDetector(
      onTap: pickAudio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(Icons.cloud_upload_outlined, color: Colors.cyanAccent, size: 40),
                const SizedBox(height: 15),
                Text(
                  audioFile == null ? "SELECT AUDIO SIGNAL" : "SIGNAL CAPTURED",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                if (audioFile != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      audioFile!.path.split('/').last,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultDisplay() {
    bool isNormal = resultMsg.contains("NORMAL");
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isNormal ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isNormal ? Colors.greenAccent : Colors.redAccent),
      ),
      child: Column(
        children: [
          const Text("DIAGNOSTIC RESULT", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 10),
          Text(
            resultMsg,
            style: TextStyle(
              color: isNormal ? Colors.greenAccent : Colors.redAccent,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: (isLoading || audioFile == null) ? null : sendAudio,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF125262),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.orangeAccent)
              : const Text("RUN ANALYSIS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
      ),
    );
  }
}


// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class AudioPredictionPage extends StatefulWidget {
//   const AudioPredictionPage({Key? key}) : super(key: key);
//
//   @override
//   State<AudioPredictionPage> createState() => _AudioPredictionPageState();
// }
//
// class _AudioPredictionPageState extends State<AudioPredictionPage> {
//   File? audioFile;
//   bool isLoading = false;
//   String resultMsg = "";
//   String baseUrl = "";
//
//   @override
//   void initState() {
//     super.initState();
//     loadUrl();
//   }
//
//   // 🔹 Load server URL from SharedPreferences
//   Future<void> loadUrl() async {
//     SharedPreferences pref = await SharedPreferences.getInstance();
//     baseUrl = pref.getString("url") ?? "";
//   }
//
//   // 🔹 Pick audio file
//   Future<void> pickAudio() async {
//     FilePickerResult? result =
//     await FilePicker.platform.pickFiles(type: FileType.audio);
//
//     if (result != null && result.files.single.path != null) {
//       setState(() {
//         audioFile = File(result.files.single.path!);
//         resultMsg = "";
//       });
//     }
//   }
//
//   // 🔹 Send audio file to Django server
//   Future<void> sendAudio() async {
//     if (audioFile == null || baseUrl.isEmpty) {
//       showError("Audio or server URL missing");
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     var uri = Uri.parse("$baseUrl/myapp/check_audio/");
//     var request = http.MultipartRequest("POST", uri);
//
//     request.files.add(
//       await http.MultipartFile.fromPath(
//         "file",
//         audioFile!.path,
//       ),
//     );
//
//     try {
//       var response = await request.send();
//
//       if (response.statusCode == 200) {
//         final responseBody = await response.stream.bytesToString();
//         final data = json.decode(responseBody);
//
//         if (data["status"] == "success") {
//           int classIndex = data["result"]["class"];
//           double confidence = (data["result"]["confidence"] as num).toDouble();
//
//           // Map class to human-readable label
//           Map<int, String> classLabels = {
//             1: "Air Leak",
//             2: "Background Noise",
//             3: "Idling",
//             4: "Normal",
//             5: "Oil Cap",
//           };
//
//           setState(() {
//             resultMsg =
//             "${classLabels[classIndex] ?? "Unknown"}";
//           });
//         } else {
//           showError(data["msg"] ?? "Prediction failed");
//         }
//       } else {
//         showError("Server error: ${response.statusCode}");
//       }
//     } catch (e) {
//       showError(e.toString());
//     }
//
//     setState(() => isLoading = false);
//   }
//
//   void showError(String msg) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(msg)));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Engine Sound Prediction"),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             const SizedBox(height: 30),
//
//             // Pick audio button
//             ElevatedButton.icon(
//               onPressed: pickAudio,
//               icon: const Icon(Icons.audiotrack),
//               label: const Text("Select Audio File"),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Show selected file
//             if (audioFile != null)
//               Text(
//                 "Selected: ${audioFile!.path.split('/').last}",
//                 style: const TextStyle(fontSize: 14),
//               ),
//
//             const SizedBox(height: 30),
//
//             // Predict button
//             ElevatedButton(
//               onPressed: isLoading ? null : sendAudio,
//               child: isLoading
//                   ? const SizedBox(
//                 width: 20,
//                 height: 20,
//                 child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//               )
//                   : const Text("Predict"),
//             ),
//
//             const SizedBox(height: 40),
//
//             // Show result
//             if (resultMsg.isNotEmpty)
//               Card(
//                 elevation: 4,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       const Text(
//                         "Prediction Result",
//                         style: TextStyle(
//                             fontSize: 20, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         resultMsg,
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//           ],
//         ),
//       ),
//     );
//   }
// }
