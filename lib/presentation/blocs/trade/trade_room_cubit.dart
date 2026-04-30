import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../domain/entities/trade_message_entity.dart';
import '../../../domain/entities/trade_room_entity.dart';
import 'trade_room_state.dart';

class TradeRoomCubit extends Cubit<TradeRoomState> {
  final FirebaseFirestore firestore;
  StreamSubscription? _streamSubscription;

  TradeRoomCubit(this.firestore) : super(TradeRoomInitial());

  Future<void> connectToRoom(String roomId) async {
    emit(TradeRoomLoading());
    _streamSubscription?.cancel();
    
    try {
      // جلب بيانات الغرفة أولاً
      final roomDoc = await firestore.collection('trade_rooms').doc(roomId).get();
      if (!roomDoc.exists) {
        emit(const TradeRoomError("Room not found"));
        return;
      }

      final room = TradeRoomEntity(
        id: roomDoc.id,
        orderId: roomDoc['orderId'],
        buyerId: roomDoc['buyerId'],
        sellerId: roomDoc['sellerId'],
        status: roomDoc['status'],
      );

      // الاستماع للرسائل بشكل فوري
      _streamSubscription = firestore
          .collection('trade_rooms')
          .doc(roomId)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snapshot) {
        final messages = snapshot.docs.map((doc) {
          return TradeMessageEntity(
            id: doc.id,
            senderId: doc['senderId'],
            message: doc['text'],
            timestamp: (doc['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
        }).toList();
        
        emit(TradeRoomLoaded(room: room, messages: messages));
      });
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  Future<void> sendMessage(String roomId, String text, String senderId) async {
    if (text.trim().isEmpty) return;
    try {
      await firestore.collection('trade_rooms').doc(roomId).collection('messages').add({
        'text': text,
        'senderId': senderId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      emit(TradeRoomError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
