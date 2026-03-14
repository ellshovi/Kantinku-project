const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendOrderNotification = functions.firestore
  .document("orders/{orderId}")
  .onCreate(async (snap, context) => {
    const order = snap.data();
    const orderId = context.params.orderId;

    try {
      const sellerDoc = await admin.firestore()
        .collection("users")
        .doc(order.penjual_id)
        .get();

      if (!sellerDoc.exists) {
        console.log("Penjual tidak ditemukan");
        return null;
      }

      const fcmToken = sellerDoc.data().fcmToken;
      if (!fcmToken) {
        console.log("Tidak ada FCM token untuk penjual");
        return null;
      }

      const itemCount = order.items ? order.items.length : 0;

      const message = {
        token: fcmToken,
        notification: {
          title: "🛎️ Pesanan Baru Masuk!",
          body: `${order.pembeli_name} memesan ${itemCount} item - Total: Rp${order.total_harga}`,
        },
        data: {
          orderId: orderId,
          type: "new_order",
          userRole: "penjual",
          buyerName: order.pembeli_name,
          totalHarga: order.total_harga.toString(),
        },
        android: {
          priority: "high",
          notification: {
            sound: "default",
            channelId: "order_channel",
          },
        },
      };

      await admin.messaging().send(message);
      console.log("Notifikasi terkirim ke penjual:", order.penjual_id);

      await snap.ref.update({ notificationSent: true });
      return null;
    } catch (error) {
      console.error("Error mengirim notifikasi:", error);
      return null;
    }
  });

// Trigger saat status order diupdate → notif ke pembeli
exports.sendOrderStatusNotification = functions.firestore
  .document("orders/{orderId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status === after.status) return null;

    try {
      const buyerDoc = await admin
        .firestore()
        .collection("pembeli")
        .doc(after.pembeli_id)
        .get();

      if (!buyerDoc.exists) return null;

      const fcmToken = buyerDoc.data().fcmToken;
      if (!fcmToken) return null;

      const statusMessages = {
        dikonfirmasi: {
          title: "✅ Pesanan Dikonfirmasi!",
          body: "Penjual sudah mengkonfirmasi pesananmu. Sedang diproses!",
        },
        sedangDisiapkan: {
          title: "👨‍🍳 Pesanan Sedang Dimasak",
          body: "Pesananmu sedang disiapkan oleh penjual.",
        },
        siapDiambil: {
          title: "🍽️ Pesanan Siap Diambil!",
          body: "Pesananmu sudah siap! Silakan ambil di kantin.",
        },
        dibatalkan: {
          title: "❌ Pesanan Dibatalkan",
          body: `Maaf, pesananmu dibatalkan. ${after.cancelReason ?? ''}`,
        },
      };

      const notifContent = statusMessages[after.status];
      if (!notifContent) return null;

      const message = {
        token: fcmToken,
        notification: notifContent,
        data: {
          orderId: context.params.orderId,
          type: "order_status",
          userRole: "pembeli",
          status: after.status,
          orderNumber: after.order_number,
        },
        android: {
          priority: "high",
          notification: {
            sound: "default",
            channelId: "order_channel",
          },
        },
      };

      await admin.messaging().send(message);
      return null;
    } catch (error) {
      console.error("Error mengirim status notifikasi:", error);
      return null;
    }
  });