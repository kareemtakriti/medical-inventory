class Offer implements Comparable<Offer> {
  int? id;
  int itemId;
  int minimumQuantity;
  bool isGiftOffer;
  int? giftQuan;
  double? discountPrice;
  Offer({
    this.id,
    required this.itemId,
    required this.minimumQuantity,
    required this.isGiftOffer,
    this.discountPrice,
    this.giftQuan,
  });

  @override
  int compareTo(Offer other){
    if(minimumQuantity < other.minimumQuantity){
      return -1;
    }else if(minimumQuantity > other.minimumQuantity){
      return 1;
    }else{
      return 0;
    }
  } 
}
