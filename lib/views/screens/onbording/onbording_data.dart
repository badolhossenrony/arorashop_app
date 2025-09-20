

import '../../../utils/app_constants.dart';

class OnBordingData {
  String imagePath;
  String title;
  String description;

  OnBordingData(
      {required this.imagePath,
      required this.title,
      required this.description});
}

List<OnBordingData> onBordingDataList = [
  OnBordingData(
      imagePath: "$rootImageDir/onbording_1.png",
      title: "Easily manage Game Top up",
      description:
          "Business monetizes deliverables to iteratively and globally leverage our value-added NFT. Going forward, our self-driving low."),
  OnBordingData(
      imagePath: "$rootImageDir/onbording_2.png",
      title: "Searching online game store",
      description:
          "Business monetizes deliverables to iteratively and globally leverage our value-added NFT. Going forward, our self-driving low."),
  OnBordingData(
      imagePath: "$rootImageDir/onbording_3.png",
      title: "Start your Gaming Process",
      description:
          "Business monetizes deliverables to iteratively and globally leverage our value-added NFT. Going forward, our self-driving low."),
];
