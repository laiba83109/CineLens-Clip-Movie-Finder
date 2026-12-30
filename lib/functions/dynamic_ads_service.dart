import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_finder/models/ad_id_model.dart';

class DynamicAdsService {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<DynamicAdIds?> getAdIds() {
    StreamController<DynamicAdIds?> controller =
        StreamController<DynamicAdIds?>();

    DynamicAdIds? currentIds;
    KhastechAdSettings? currentCustom;
    LiftoffAdSettings? currentLiftoff;

    void emitUpdate() {
      if (currentIds != null) {
        controller.add(currentIds!.copyWith(
          customAds: currentCustom,
          liftoffAds: currentLiftoff,
        ));
      }
    }

    final admobSub =
        firestore.collection('Ads').doc('Admob').snapshots().listen((event) {
      if (event.exists) {
        currentIds = DynamicAdIds.fromMap(event.data() as Map<String, dynamic>);
        emitUpdate();
      }
    });

    final khastechSub =
        firestore.collection('Ads').doc('khastech').snapshots().listen((event) {
      if (event.exists) {
        currentCustom =
            KhastechAdSettings.fromMap(event.data() as Map<String, dynamic>);
        emitUpdate();
      }
    });

    final liftoffSub =
        firestore.collection('Ads').doc('Liftoff').snapshots().listen((event) {
      if (event.exists) {
        currentLiftoff =
            LiftoffAdSettings.fromMap(event.data() as Map<String, dynamic>);
        emitUpdate();
      }
    });

    controller.onCancel = () {
      admobSub.cancel();
      khastechSub.cancel();
      liftoffSub.cancel();
    };

    return controller.stream;
  }

  Stream<KhastechAdSettings?> getKhastechSettings() {
    return firestore.collection('ADS').doc('khastech').snapshots().map((event) {
      print("khastechadsettings  are ${(event.data())}");
      return event.data() == null
          ? null
          : KhastechAdSettings.fromMap(event.data()!);
    });
  }
}
