import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/domain/entities/app_user.dart';
import 'package:social_lite/features/auth/presentation/components/my_textfield.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_lite/features/post/domain/entities/post.dart';
import 'package:social_lite/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_lite/features/post/presentation/cubits/post_states.dart';

class UploadPostPage extends StatefulWidget {
  const UploadPostPage({super.key});

  @override
  State<UploadPostPage> createState() => _UploadPostPageState();
}

class _UploadPostPageState extends State<UploadPostPage> {
  // mobile image pick
  PlatformFile? imagePickedFile;
  // web image pick
  Uint8List? webImage;
  // text controller -> caption
  final textController = TextEditingController();
  // current user
  AppUser? currentUser;

  @override
  void initState() {
    getCurrentUser();
    super.initState();
  }

  void getCurrentUser() {
    final authCubit = context.read<AuthCubit>();
    currentUser = authCubit.currentUser;
  }

  // pick image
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

  // create & upload post
  void uploadPost() {
    // check if both image & caption are provided
    if (imagePickedFile == null || textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Both image and caption are required')),
      );
      return;
    }

    // create a new post object
    final newPost = Post(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: currentUser!.uid,
      userName: currentUser!.name,
      text: textController.text,
      imageUrl: '',
      timeStamp: DateTime.now(),
      likes: [],
      comments: [],
    );

    // post cubit
    final postCubit = context.read<PostCubit>();

    // web upload
    if (kIsWeb) {
      postCubit.createPost(newPost, imageBytes: imagePickedFile!.bytes);
    }
    // mobile upload
    else {
      postCubit.createPost(newPost, imagePath: imagePickedFile!.path);
    }
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // BLoC Consumer = Builder + Listener
    return BlocConsumer<PostCubit, PostStates>(
      builder: (context, state) {
        debugPrint(state.toString());
        // loading or uploading
        if (state is PostsLoading || state is PostUploading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // build upload page
        return buildUploadPage();
      },

      // goto previous page when upload is done & posts are loaded
      listener: (context, state) {
        if (state is PostsLoaded) {
          Navigator.pop(context);
        }
      },
    );
  }

  Widget buildUploadPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Post'),
        foregroundColor: Theme.of(context).colorScheme.primary,
        actions: [IconButton(onPressed: uploadPost, icon: Icon(Icons.upload))],
      ),
      body: Column(
        spacing: 16,
        children: [
          // image preview for web
          if (kIsWeb && webImage != null) Image.memory(webImage!),
          // image preview for mobile
          if (!kIsWeb && imagePickedFile != null)
            Image.file(File(imagePickedFile!.path!)),

          // pick image button
          MaterialButton(
            onPressed: pickImage,
            color: Colors.blue,
            child: const Text('pick image'),
          ),

          // caption text box
          MyTextfield(
            controller: textController,
            hintText: 'Caption',
            obscureText: false,
          ),
        ],
      ),
    );
  }
}
