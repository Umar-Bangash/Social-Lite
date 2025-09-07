import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/presentation/components/my_textfield.dart';
import 'package:social_lite/features/profile/presentation/components/user_tile.dart';
import 'package:social_lite/features/search/presentation/cubits/search_cubit.dart';
import 'package:social_lite/features/search/presentation/cubits/search_states.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final searchController = TextEditingController();
  late final searchCubit = context.read<SearchCubit>();

  void onSearchChanged() {
    final query = searchController.text;
    searchCubit.searchUsers(query);
  }

  @override
  void initState() {
    super.initState();
    searchController.addListener(onSearchChanged);
  }

  @override
  void dispose() {
    super.dispose();
    searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: MyTextfield(
          controller: searchController,
          hintText: 'Search users ...',
          obscureText: false,
        ),
      ),
      body: BlocBuilder<SearchCubit, SearchStates>(
        builder: (context, state) {
          // loaded
          if (state is SearchLoaded) {
            // no users ...
            if (state.users.isEmpty) {
              return Center(child: const Text('No user found'));
            }

            // users
            return ListView.builder(
              itemCount: state.users.length,
              itemBuilder: (context, index) {
                final user = state.users[index];
                return UserTile(user: user!);
              },
            );
          }
          // loading
          else if (state is SearchLoading) {
            return Center(child: CircularProgressIndicator());
          }
          // error
          else if (state is SearchError) {
            return Center(child: Text(state.message));
          }

          // defaul
          return const Center(child: Text('Start searching for users..'));
        },
      ),
    );
  }
}
