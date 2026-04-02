import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wechatmoments/presentation/widgets/tweet_widget.dart';
import '../bloc/moment_bloc.dart';
import '../bloc/moment_event.dart';
import '../bloc/moment_state.dart';

class MomentsScreen extends StatefulWidget {
  const MomentsScreen({super.key});

  @override
  State<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends State<MomentsScreen> {
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<MomentBloc>().add(FetchMoments());

    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        context.read<MomentBloc>().add(LoadMoreMoments());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Moments")),
      body: BlocBuilder<MomentBloc, MomentState>(
        builder: (context, state) {
          if (state is MomentLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MomentLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<MomentBloc>().add(RefreshMoments());
              },
              child: ListView.builder(
                controller: scrollController,
                itemCount: state.tweets.length,
                itemBuilder: (context, index) {
                  return TweetItem(tweet: state.tweets[index]);
                },
              ),
            );
          } else {
            return const Center(
              child: Text("Error"),
            );
          }
        },
      ),
    );
  }
}
