import 'package:art_connect/models/image_object.dart';

class LocalDatabaseForTesting {

   List<ImageObject> localImages = [];


  void initLocalData () {
    ImageObject img0 = ImageObject("0", null, "Misty Morning", 
                                    "It all fades to grey..", 
                                    ["watercolor", "impressionist"]);
    
    ImageObject img1 = ImageObject("1", null, "Midnight", 
                                    "You can't see me", 
                                    ["anime", "experimental"]);
    ImageObject img2 = ImageObject("2", null, "White", 
                                    "Flashbang", 
                                    ["boring", "sellout"]);

  localImages.add(img0);
  localImages.add(img1);
  localImages.add(img2);

  }

}