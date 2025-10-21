import 'dart:io';

class ImageObject {

  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];

  ImageObject(this.imageId, this._imageFile, this.imageTitle, this.imageDescription, this.imageTags);

}