import 'package:youtube_explode_dart/youtube_explode_dart.dart';

void main() async {
  print('Initializing YouTube Search test...');
  final yt = YoutubeExplode();
  
  try {
    final query = 'the weeknd audio';
    print('Searching for: $query');
    final searchResults = await yt.search.search(query);
    
    final video = searchResults.first;
    print('Found video: ${video.title} (ID: ${video.id.value})');
    
    final manifest = await yt.videos.streamsClient.getManifest(video.id);
    print('Manifest fetched successfully.');
    
    final audioStream = manifest.audioOnly.withHighestBitrate();
    print('Audio URL: ${audioStream.url}');
    
    print('Search test SUCCESSFUL!');
  } catch (e) {
    print('Search test FAILED: $e');
  } finally {
    yt.close();
  }
}

