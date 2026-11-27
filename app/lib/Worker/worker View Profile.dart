import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';

// Note: Replace this import with your actual path
// import 'package:exhaust_ai/Worker/worker%20homepage.dart';

/// ===================================================================
/// 1. VIEW PROFILE PAGE - CYBER DESIGN
/// ===================================================================
class ViewProfilePage extends StatefulWidget {
  const ViewProfilePage({Key? key}) : super(key: key);

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage> {
  bool _loading = true;
  Map<String, dynamic> _data = {};
  String baseUrl = "";

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url") ?? "";
    String lid = prefs.getString("lid") ?? "";

    try {
      final response = await http.post(
        Uri.parse(baseUrl + "/myapp/Viewprofile/"),
        body: {"lid": lid},
      );
      final json = jsonDecode(response.body);

      if (json["status"] == "ok") {
        setState(() {
          _data = {
            "name": json["name"] ?? "",
            "email": json["email"] ?? "",
            "phone": json["phone"] ?? "",
            "gender": (json["gender"] ?? "").toString().toLowerCase(),
            "place": json["place"] ?? "",
            "pin": json["pin"] ?? "",
            "district": json["district"] ?? "",
            "dob": json["dob"] ?? "",
            "photo_url": json['photo'] ?? "",
          };
          _loading = false;
        });
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF9800)))
          : Stack(
        children: [
          // Background Image with Dark Gradient
          Container(
            height: 400,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/worker_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                expandedHeight: 250,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildProfileHeader(),
                      const SizedBox(height: 30),
                      _buildInfoSection(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF125262),
        onPressed: () async {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EditProfilePage(initialData: _data)),
          );
          if (updated == true) _loadProfile();
        },
        icon: const Icon(Icons.edit_note, color: Colors.white),
        label: const Text("Update Profile", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.orangeAccent, width: 2),
            boxShadow: [
              BoxShadow(color: Colors.orangeAccent.withOpacity(0.2), blurRadius: 20, spreadRadius: 5)
            ],
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundImage: _data["photo_url"] != ""
                ? NetworkImage(baseUrl + _data["photo_url"])
                : null,
            child: _data["photo_url"] == "" ? const Icon(Icons.person, size: 60) : null,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          _data["name"] ?? "User Name",
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        Text(
          _data["email"] ?? "",
          style: TextStyle(color: Colors.white.withOpacity(0.6), letterSpacing: 1.1),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              _infoTile(Icons.phone, "Phone", _data["phone"]),
              _infoTile(Icons.wc, "Gender", _data["gender"]),
              _infoTile(Icons.cake, "Birthday", _data["dob"]),
              const Divider(color: Colors.white10, height: 30),
              _infoTile(Icons.location_on, "Location", "${_data["place"]}, ${_data["district"]}"),
              _infoTile(Icons.pin_drop, "Pincode", _data["pin"]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.orangeAccent, size: 22),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              Text(value ?? "N/A", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

/// ===================================================================
/// 2. EDIT PROFILE PAGE - GLASSMORPHIC FORM
/// ===================================================================
class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  const EditProfilePage({Key? key, this.initialData}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final place = TextEditingController();
  final district = TextEditingController();
  final dob = TextEditingController();
  final pin = TextEditingController();

  String selectedGender = "";
  String? photoUrl;
  XFile? newPhoto;
  bool loading = false;
  String baseUrl = "";
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final d = widget.initialData ?? {};
    name.text = d["name"] ?? "";
    email.text = d["email"] ?? "";
    phone.text = d["phone"] ?? "";
    place.text = d["place"] ?? "";
    district.text = d["district"] ?? "";
    dob.text = d["dob"] ?? "";
    pin.text = d["pin"] ?? "";
    selectedGender = (d["gender"] ?? "male").toString().toLowerCase();
    photoUrl = d["photo_url"] ?? "";
    loadPrefs();
  }

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => baseUrl = prefs.getString("url") ?? "");
  }

  Future<void> updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    final prefs = await SharedPreferences.getInstance();
    String lid = prefs.getString("lid") ?? "";

    try {
      var req = http.MultipartRequest("POST", Uri.parse(baseUrl + "/myapp/Edit_profile/"));
      req.fields.addAll({
        "lid": lid, "name": name.text, "email": email.text, "place": place.text,
        "district": district.text, "pincode": pin.text, "phone": phone.text,
        "dob": dob.text, "gender": selectedGender
      });

      if (newPhoto != null) {
        req.files.add(await http.MultipartFile.fromPath("photo", newPhoto!.path));
      }

      var response = await req.send();
      if (response.statusCode == 200) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset('assets/worker_bg.jpg', fit: BoxFit.cover),
          ),
          // Dark Blur Layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.black.withOpacity(0.6)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text("Edit Profile", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildAvatarPicker(),
                    const SizedBox(height: 30),
                    _buildGlassCard(),
                    const SizedBox(height: 30),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarPicker() {
    return GestureDetector(
      onTap: () async {
        final img = await picker.pickImage(source: ImageSource.gallery);
        if (img != null) setState(() => newPhoto = img);
      },
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: const Color(0xFF125262),
            backgroundImage: newPhoto != null
                ? FileImage(File(newPhoto!.path))
                : (photoUrl != "" ? NetworkImage(baseUrl + photoUrl!) : null) as ImageProvider?,
            child: (newPhoto == null && photoUrl == "") ? const Icon(Icons.camera_alt, color: Colors.white) : null,
          ),
          const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.orangeAccent,
            child: Icon(Icons.edit, size: 18, color: Colors.black),
          )
        ],
      ),
    );
  }

  Widget _buildGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _editField(name, "Full Name", Icons.person_outline),
              _editField(email, "Email", Icons.alternate_email),
              _editField(phone, "Phone", Icons.phone_iphone),
              _editField(place, "Place", Icons.business),
              _editField(district, "District", Icons.map),
              _editField(pin, "Pincode", Icons.pin_drop),
              const SizedBox(height: 10),
              _buildGenderSelect(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editField(TextEditingController controller, String hint, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.orangeAccent),
          labelText: hint,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.orangeAccent)),
        ),
      ),
    );
  }

  Widget _buildGenderSelect() {
    return DropdownButtonFormField<String>(
      value: selectedGender,
      dropdownColor: const Color(0xFF125262),
      items: ["male", "female", "other"].map((g) => DropdownMenuItem(value: g, child: Text(g.toUpperCase(), style: const TextStyle(color: Colors.white)))).toList(),
      onChanged: (v) => setState(() => selectedGender = v!),
      decoration: const InputDecoration(
        labelText: "Gender",
        labelStyle: TextStyle(color: Colors.white70),
        prefixIcon: Icon(Icons.wc, color: Colors.orangeAccent),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(colors: [Color(0xFF125262), Color(0xFF1a6d7f)]),
      ),
      child: ElevatedButton(
        onPressed: loading ? null : updateProfile,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("SAVE CHANGES", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
      ),
    );
  }
}



// import 'dart:io';
// import 'dart:convert';
// import 'package:exhaust_ai/Worker/worker%20homepage.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http_parser/http_parser.dart';
//
// /// ===============================
// /// VIEW PROFILE PAGE - MODERN DESIGN
// /// ===============================
// class ViewProfilePage extends StatefulWidget {
//   const ViewProfilePage({Key? key}) : super(key: key);
//
//   @override
//   State<ViewProfilePage> createState() => _ViewProfilePageState();
// }
//
// class _ViewProfilePageState extends State<ViewProfilePage> {
//   bool _loading = true;
//   Map<String, dynamic> _data = {};
//   String baseUrl = "";
//   String imgBase = "";
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProfile();
//   }
//
//   Future<void> _loadProfile() async {
//     final prefs = await SharedPreferences.getInstance();
//     baseUrl = prefs.getString("url") ?? "";
//     imgBase = prefs.getString("imgurl") ?? "";
//     String lid = prefs.getString("lid") ?? "";
//
//     try {
//       final response = await http.post(
//         Uri.parse(baseUrl + "/myapp/Viewprofile/"),
//         body: {"lid": lid},
//       );
//
//       final json = jsonDecode(response.body);
//       print(json);
//
//       if (json["status"] == "ok") {
//         setState(() {
//           _data = {
//             "name": json["name"] ?? "",
//             "email": json["email"] ?? "",
//             "phone": json["phone"] ?? "",
//             "gender": (json["gender"] ?? "").toString().toLowerCase(),
//             "place": json["place"] ?? "",
//             "pin": json["pin"] ?? "",
//             "district": json["district"] ?? "",
//             "dob": json["dob"] ?? "",
//             "photo_url": json['photo'] ?? "",
//           };
//           _loading = false;
//         });
//       }
//     } catch (e) {
//       print("Error loading profile: $e");
//       setState(() => _loading = false);
//     }
//   }
//
//   void _openEdit() async {
//     final updated = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => EditProfilePage(initialData: _data)),
//     );
//
//     if (updated == true) {
//       _loadProfile();
//     }
//   }
//
//   Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
//     return Container(
//       margin: EdgeInsets.only(bottom: 12),
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: color, size: 24),
//           ),
//           SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[800],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       body: _loading
//           ? Center(child: CircularProgressIndicator(color: Color(0xFF125262)))
//           : CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 280,
//             pinned: true,
//             backgroundColor: Color(0xFF125262),
//             leading: IconButton(
//               icon: Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () {
//                 Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(builder: (_) => WorkerHome(title: '')),
//                       (route) => false,
//                 );
//               },
//             ),
//             actions: [
//               IconButton(
//                 icon: Container(
//                   padding: EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(Icons.edit, color: Colors.white, size: 20),
//                 ),
//                 onPressed: _openEdit,
//               ),
//               SizedBox(width: 8),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Color(0xFF125262),
//                       Color(0xFF1a6d7f),
//                     ],
//                   ),
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SizedBox(height: 60),
//                     Container(
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(color: Colors.white, width: 4),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             blurRadius: 20,
//                             offset: Offset(0, 8),
//                           ),
//                         ],
//                       ),
//                       child: CircleAvatar(
//                         radius: 65,
//                         backgroundColor: Colors.white,
//                         backgroundImage: _data["photo_url"] != "" &&
//                             _data["photo_url"] != null
//                             ? NetworkImage(baseUrl + _data["photo_url"])
//                             : null,
//                         child: _data["photo_url"] == null ||
//                             _data["photo_url"] == ""
//                             ? Icon(Icons.person,
//                             size: 70, color: Color(0xFF125262))
//                             : null,
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       _data["name"] ?? "N/A",
//                       style: TextStyle(
//                         fontSize: 26,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     SizedBox(height: 4),
//                     Container(
//                       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         _data["email"] ?? "N/A",
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.white.withOpacity(0.9),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Personal Information',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF125262),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   _buildInfoCard(
//                     Icons.phone_outlined,
//                     "Phone Number",
//                     _data["phone"] ?? "N/A",
//                     Colors.blue,
//                   ),
//                   _buildInfoCard(
//                     Icons.person_outline,
//                     "Gender",
//                     (_data["gender"] ?? "N/A").toString().toUpperCase(),
//                     Colors.purple,
//                   ),
//                   _buildInfoCard(
//                     Icons.cake_outlined,
//                     "Date of Birth",
//                     _data["dob"] ?? "N/A",
//                     Colors.orange,
//                   ),
//                   SizedBox(height: 24),
//                   Text(
//                     'Location Details',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF125262),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   _buildInfoCard(
//                     Icons.location_city_outlined,
//                     "Place",
//                     _data["place"] ?? "N/A",
//                     Colors.green,
//                   ),
//                   _buildInfoCard(
//                     Icons.map_outlined,
//                     "District",
//                     _data["district"] ?? "N/A",
//                     Colors.teal,
//                   ),
//                   _buildInfoCard(
//                     Icons.pin_drop_outlined,
//                     "Pincode",
//                     _data["pin"] ?? "N/A",
//                     Colors.red,
//                   ),
//                   SizedBox(height: 20),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: _openEdit,
//         backgroundColor: Color(0xFF125262),
//         icon: Icon(Icons.edit),
//         label: Text('Edit Profile'),
//       ),
//     );
//   }
// }
//
// /// ===================================================================
// /// EDIT PROFILE PAGE
// /// ===================================================================
//
// class EditProfilePage extends StatefulWidget {
//   final Map<String, dynamic>? initialData;
//
//   const EditProfilePage({Key? key, this.initialData}) : super(key: key);
//
//   @override
//   State<EditProfilePage> createState() => _EditProfilePageState();
// }
//
// class _EditProfilePageState extends State<EditProfilePage> {
//   final _formKey = GlobalKey<FormState>();
//
//   final name = TextEditingController();
//   final email = TextEditingController();
//   final phone = TextEditingController();
//   final place = TextEditingController();
//   final district = TextEditingController();
//   final dob = TextEditingController();
//   final pin = TextEditingController();
//
//   String selectedGender = "";
//   String? photoUrl;
//   XFile? newPhoto;
//
//   bool loading = false;
//   String baseUrl = "";
//   final picker = ImagePicker();
//
//   @override
//   void initState() {
//     super.initState();
//
//     final d = widget.initialData ?? {};
//     name.text = d["name"] ?? "";
//     email.text = d["email"] ?? "";
//     phone.text = d["phone"] ?? "";
//     place.text = d["place"] ?? "";
//     district.text = d["district"] ?? "";
//     dob.text = d["dob"] ?? "";
//     pin.text = d["pin"] ?? "";
//     selectedGender = (d["gender"] ?? "").toString().toLowerCase();
//     photoUrl = d["photo"] ?? "";
//
//     loadPrefs();
//   }
//
//   Future<void> loadPrefs() async {
//     final prefs = await SharedPreferences.getInstance();
//     baseUrl = prefs.getString("url") ?? "";
//   }
//
//   Future<void> pickPhoto() async {
//     final img = await picker.pickImage(source: ImageSource.gallery);
//     if (img != null) setState(() => newPhoto = img);
//   }
//
//   Future<void> updateProfile() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => loading = true);
//     final prefs = await SharedPreferences.getInstance();
//     String lid = prefs.getString("lid") ?? "";
//
//     try {
//       var req = http.MultipartRequest(
//         "POST",
//         Uri.parse(baseUrl + "/myapp/Edit_profile/"),
//       );
//
//       req.fields["lid"] = lid;
//       req.fields["name"] = name.text;
//       req.fields["email"] = email.text;
//       req.fields["place"] = place.text;
//       req.fields["district"] = district.text;
//       req.fields["pincode"] = pin.text;
//       req.fields["phone"] = phone.text;
//       req.fields["dob"] = dob.text;
//       req.fields["gender"] = selectedGender;
//
//       if (newPhoto != null) {
//         File img = File(newPhoto!.path);
//         req.files.add(
//           await http.MultipartFile.fromPath(
//             "photo",
//             img.path,
//             contentType: MediaType("photo", "jpeg"),
//           ),
//         );
//       }
//
//       var response = await req.send();
//       var respStr = await http.Response.fromStream(response);
//       var body = jsonDecode(respStr.body);
//
//       if (body["status"] == "ok") {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Profile updated successfully")),
//         );
//         Navigator.pop(context, true);
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Update failed")),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//
//     setState(() => loading = false);
//   }
//
//   Widget _imagePreview() {
//     if (newPhoto != null) {
//       return ClipOval(
//         child: Image.file(
//           File(newPhoto!.path),
//           width: 110,
//           height: 110,
//           fit: BoxFit.cover,
//         ),
//       );
//     }
//
//     if (photoUrl != null && photoUrl!.isNotEmpty) {
//       return ClipOval(
//         child: Image.network(
//           baseUrl + photoUrl!,
//           width: 110,
//           height: 110,
//           fit: BoxFit.cover,
//         ),
//       );
//     }
//     return Icon(Icons.person, size: 60, color: Colors.white);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Edit Profile"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               GestureDetector(
//                 onTap: pickPhoto,
//                 child: CircleAvatar(
//                   radius: 55,
//                   backgroundColor: Colors.deepPurple,
//                   child: _imagePreview(),
//                 ),
//               ),
//               SizedBox(height: 8),
//               Text("Tap to change photo",
//                   style: TextStyle(color: Colors.grey)),
//
//               SizedBox(height: 20),
//
//               _input(name, "Full Name", Icons.person),
//               SizedBox(height: 15),
//
//               _input(email, "Email", Icons.email,
//                   validator: (v) => v!.contains("@") ? null : "Invalid email"),
//               SizedBox(height: 15),
//
//               _input(phone, "Phone", Icons.phone,
//                   validator: (v) =>
//                   v!.length == 10 ? null : "Enter 10 digit number"),
//               SizedBox(height: 15),
//
//               _input(place, "Place", Icons.location_city),
//               SizedBox(height: 15),
//
//               _input(district, "District", Icons.map),
//               SizedBox(height: 15),
//
//               _input(pin, "Pincode", Icons.pin,
//                   validator: (v) =>
//                   v!.length == 6 ? null : "Enter 6 digit pincode"),
//               SizedBox(height: 15),
//
//               DropdownButtonFormField<String>(
//                 value: selectedGender.isNotEmpty
//                     ? selectedGender
//                     : null,
//                 items: ["male", "female", "other"]
//                     .map((e) =>
//                     DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
//                     .toList(),
//                 decoration: InputDecoration(
//                   labelText: "Gender",
//                   border: OutlineInputBorder(),
//                 ),
//                 onChanged: (v) => selectedGender = v!,
//                 validator: (v) => v == null ? "Select gender" : null,
//               ),
//               SizedBox(height: 15),
//
//               TextFormField(
//                 controller: dob,
//                 decoration: InputDecoration(
//                   labelText: "Date of Birth",
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.calendar_today),
//                 ),
//                 readOnly: true,
//                 onTap: () async {
//                   DateTime? picked = await showDatePicker(
//                     context: context,
//                     initialDate: DateTime.now(),
//                     firstDate: DateTime(1950),
//                     lastDate: DateTime.now(),
//                   );
//
//                   if (picked != null) {
//                     dob.text =
//                     "${picked.year}-${picked.month}-${picked.day}";
//                   }
//                 },
//               ),
//
//               SizedBox(height: 25),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : updateProfile,
//                   style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.deepPurple),
//                   child: loading
//                       ? CircularProgressIndicator(color: Colors.white)
//                       : Text("Update Profile"),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _input(TextEditingController c, String label, IconData icon,
//       {String? Function(String?)? validator}) {
//     return TextFormField(
//       controller: c,
//       validator: validator ??
//               (v) {
//             if (v!.isEmpty) return "Enter $label";
//             return null;
//           },
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(),
//       ),
//     );
//   }
// }