import 'dart:io';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/presentation/components/my_textfield.dart';
import 'package:social_lite/features/profile/domain/entities/profile_user.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_states.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileUser user;
  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // mobile image pick
  PlatformFile? imagePickedFile;

  // web image pick
  Uint8List? webImage;

  final bioTextController = TextEditingController();

  // pick image method
  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: kIsWeb,
    );
    if (result != null) {
      setState(() {
        imagePickedFile = result.files.first;

        if (kIsWeb) {
          webImage = imagePickedFile!.bytes;
        }
      });
    }
  }

  // upadte profile button pressed
  void updateProfile() async {
    // profile cubit
    final profileCubit = context.read<ProfileCubit>();

    // prepare images & data
    final String uid = widget.user.uid;
    final imageMobilePath = kIsWeb ? null : imagePickedFile?.path;
    final imageWebBytes = kIsWeb ? imagePickedFile?.bytes : null;
    final String? newBio =
        (bioTextController.text.isNotEmpty ? bioTextController.text : null);

    if (imagePickedFile != null || newBio != null) {
      profileCubit.updateProfile(
        uid: uid,
        newBio: newBio,
        imageMobilePath: imageMobilePath,
        imageWebBytes: imageWebBytes,
      );
    }
    // nothing to update -> got to previous page
    else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        // profile loading ...
        if (state is ProfileLoading) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        // edit form
        return buildEditPage();
      },
      listener: (context, state) {
        if (state is ProfileLoaded) {
          Navigator.pop(context);
        }
      },
    );
  }

  Widget buildEditPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Page'),
        foregroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(onPressed: updateProfile, icon: Icon(Icons.upload)),
        ],
      ),
      body: Column(
        children: [
          // profile picture
          Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.secondary,
            ),
            clipBehavior: Clip.hardEdge,
            child:
                // dispaly selected image for mobile
                (!kIsWeb && imagePickedFile != null)
                    ? Image.file(
                      File(imagePickedFile!.path!),
                      fit: BoxFit.cover,
                    )
                    :
                    // display selected image for weeb
                    (kIsWeb && webImage != null)
                    ? Image.memory(webImage!, fit: BoxFit.cover)
                    :
                    // no image selected -> display existing profile pic
                    CachedNetworkImage(
                      imageUrl: widget.user.profileImageUrl,
                      // loading...
                      placeholder:
                          (context, url) =>
                              Center(child: CircularProgressIndicator()),
                      // error -> falied to load
                      errorWidget:
                          (context, url, error) => Icon(
                            Icons.person,
                            size: 72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      // loaded
                      imageBuilder:
                          (context, imageProvider) =>
                              Image(image: imageProvider, fit: BoxFit.cover),
                    ),
          ),
          const SizedBox(height: 20),
          // pick image button
          Center(
            child: MaterialButton(
              onPressed: pickImage,
              color: Colors.blue,
              child: const Text('Pick Image'),
            ),
          ),
          // bio text
          Text('bio'),
          const SizedBox(height: 10),
          // txt - field
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: MyTextfield(
              controller: bioTextController,
              hintText: 'Type Bio',
              obscureText: false,
            ),
          ),
        ],
      ),
    );
  }
}
