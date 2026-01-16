import 'package:flutter/material.dart';

class ImagePreview extends StatelessWidget {
  const ImagePreview({
    Key? key,
    required this.padding,
    required this.imageSize,
    required this.image,
    required this.isLoading,
  }) : super(key: key);

  final EdgeInsetsGeometry padding;
  final double imageSize;
  final Image image;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: imageSize + padding.horizontal,
      height: imageSize + padding.vertical,
      padding: padding,
      decoration: const BoxDecoration(color: Colors.white),
      child: LoadingContainer(
        loading: isLoading,
        child: image,
      ),
    );
  }
}

class LoadingContainer extends StatelessWidget {
  const LoadingContainer({
    Key? key,
    required this.loading,
    required this.child,
  }) : super(key: key);

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Visibility(
          visible: loading,
          child: Container(
            color: Colors.black.withOpacity(0.7),
            child: const Center(child: CircularProgressIndicator()),
          ),
        )
      ],
    );
  }
}
