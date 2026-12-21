const {onDocumentUpdated} = require("firebase-functions/v2/firestore");
const {admin, db, fcm} = require("./adminConfig");

/**
 * Sends a push notification to the rider when their trip status changes.
 */
exports.onTripStatusChanged = onDocumentUpdated(
    "trips/{tripId}",
    async (event) => {
      const beforeData = event.data.before ? event.data.before.data() : null;
      const afterData = event.data.after ? event.data.after.data() : null;
      const tripId = event.params.tripId;

      if (!beforeData || !afterData) {
        return null;
      }

      // Only trigger if status actually changed
      if (beforeData.status === afterData.status) {
        return null;
      }

      const riderId = afterData.userId || afterData.riderId;
      if (!riderId) {
        console.log(`Trip ${tripId} has no rider ID attached.`);
        return null;
      }

      const newStatus = afterData.status;

      try {
        // Fetch rider's user profile to obtain FCM token and preferred language
        const riderDoc = await db.collection("users").doc(riderId).get();
        if (!riderDoc.exists) {
          console.log(`Rider document users/${riderId} not found.`);
          return null;
        }

        const riderData = riderDoc.data() || {};
        const fcmToken = riderData.fcmToken;
        if (!fcmToken) {
          console.log(`No FCM token registered for rider ${riderId}.`);
          return null;
        }

        // Default to Moroccan French ('fr'); support 'ar' and 'en'
        const lang = riderData.language === "en" ?
          "en" :
          (riderData.language === "ar" ? "ar" : "fr");
        let title = "";
        let body = "";

        switch (newStatus) {
          case "driver_accepted": {
            const driverName = afterData.driverName || (
              lang === "en" ? "A driver" :
                (lang === "ar" ? "أحد السائقين" : "Un chauffeur")
            );
            const vehicleInfo = afterData.carModel ?
              (lang === "en" ?
                ` in a ${afterData.carModel}` :
                ` (${afterData.carModel})`) :
              "";
            if (lang === "en") {
              title = "Driver Found! 🚗";
              body = `${driverName}${vehicleInfo} has accepted your ride ` +
                "and is on the way.";
            } else if (lang === "ar") {
              title = "تم العثور على سائق! 🚗";
              body = `قبل ${driverName}${vehicleInfo} رحلتك وهو في الطريق إليك.`;
            } else {
              title = "Chauffeur trouvé ! 🚗";
              body = `${driverName}${vehicleInfo} a accepté votre course ` +
                "et est en route.";
            }
            break;
          }
          case "driver_arrived": {
            const driverName = afterData.driverName || (
              lang === "en" ? "Your driver" :
                (lang === "ar" ? "سائقك" : "Votre chauffeur")
            );
            if (lang === "en") {
              title = "Driver Arrived! 📍";
              body = `${driverName} has arrived at your pickup location.`;
            } else if (lang === "ar") {
              title = "وصل السائق! 📍";
              body = `وصل ${driverName} إلى نقطة الانطلاق.`;
            } else {
              title = "Chauffeur arrivé ! 📍";
              body = `${driverName} est arrivé à votre point de départ.`;
            }
            break;
          }
          case "in_progress": {
            if (lang === "en") {
              title = "Trip Started 🛣️";
              body = "Your ride is underway. Have a safe journey!";
            } else if (lang === "ar") {
              title = "بدأت الرحلة 🛣️";
              body = "رحلتك جارية الآن. نتمنى لك رحلة آمنة!";
            } else {
              title = "Course démarrée 🛣️";
              body = "Votre course est en cours. Bonne route !";
            }
            break;
          }
          case "completed": {
            const fare = afterData.fare ?
              `$${Number(afterData.fare).toFixed(2)}` :
              "";
            if (lang === "en") {
              title = "Trip Completed 🎉";
              body = fare ?
                `You have arrived at your destination. Total fare: ${fare}.` :
                "You have arrived at your destination. Thank you for riding!";
            } else if (lang === "ar") {
              title = "اكتملت الرحلة 🎉";
              body = fare ?
                `لقد وصلت إلى وجهتك. المجموع: ${fare}.` :
                "لقد وصلت إلى وجهتك. شكراً لاختيارك طريقنا!";
            } else {
              title = "Course terminée 🎉";
              body = fare ?
                `Vous êtes arrivé à destination. Tarif total : ${fare}.` :
                "Vous êtes arrivé à destination. Merci d'avoir choisi TarikNa !";
            }
            break;
          }
          case "cancelled": {
            const reason = afterData.cancelledReason || afterData.cancelReason;
            if (lang === "en") {
              title = "Trip Cancelled ❌";
              body = reason ?
                `Your trip was cancelled: ${reason}` :
                "Your trip has been cancelled.";
            } else if (lang === "ar") {
              title = "تم إلغاء الرحلة ❌";
              body = reason ?
                `تم إلغاء رحلتك: ${reason}` :
                "تم إلغاء رحلتك.";
            } else {
              title = "Course annulée ❌";
              body = reason ?
                `Votre course a été annulée : ${reason}` :
                "Votre course a été annulée.";
            }
            break;
          }
          case "no_drivers_available": {
            if (lang === "en") {
              title = "No Drivers Available ⚠️";
              body = "We could not find a nearby driver. Please try again shortly.";
            } else if (lang === "ar") {
              title = "لا يوجد سائقون متاحون ⚠️";
              body = "لم نتمكن من العثور على سائق قريب. يرجى المحاولة لاحقاً.";
            } else {
              title = "Aucun chauffeur disponible ⚠️";
              body = "Aucun chauffeur disponible à proximité. " +
                "Veuillez réessayer dans un instant.";
            }
            break;
          }
          default:
            // Unmonitored status change
            return null;
        }

        const message = {
          token: fcmToken,
          notification: {
            title: title,
            body: body,
          },
          data: {
            tripId: tripId,
            status: String(newStatus),
            click_action: "FLUTTER_NOTIFICATION_CLICK",
          },
          android: {
            priority: "high",
            notification: {
              channelId: "high_importance_channel",
              sound: "default",
              clickAction: "FLUTTER_NOTIFICATION_CLICK",
            },
          },
          apns: {
            payload: {
              aps: {
                alert: {
                  title: title,
                  body: body,
                },
                sound: "default",
                badge: 1,
              },
            },
          },
        };

        console.log(
            `Sending FCM notification to rider ${riderId} ` +
            `for trip ${tripId} (${newStatus})`,
        );
        const response = await fcm.send(message);
        console.log(`Successfully sent message to rider: ${response}`);
        return response;
      } catch (error) {
        console.error(
            `Error sending push notification for trip ${tripId}:`,
            error,
        );

        // Remove stale/unregistered token if device unregistered
        if (
          error.code === "messaging/registration-token-not-registered" ||
          error.code === "messaging/invalid-registration-token"
        ) {
          console.log(`Cleaning up invalid FCM token for rider ${riderId}`);
          await db.collection("users").doc(riderId).update({
            fcmToken: admin.firestore.FieldValue.delete(),
          });
        }
        return null;
      }
    },
);
