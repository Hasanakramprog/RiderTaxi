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

        // Default to Moroccan French ('fr') unless rider explicitly chose 'en'
        const isEnglish = riderData.language === "en";
        let title = "";
        let body = "";

        switch (newStatus) {
          case "driver_accepted": {
            const driverName =
              afterData.driverName || (isEnglish ? "A driver" : "Un chauffeur");
            const vehicleInfo = afterData.carModel ?
              (isEnglish ?
                ` in a ${afterData.carModel}` :
                ` (${afterData.carModel})`) :
              "";
            title = isEnglish ? "Driver Found! 🚗" : "Chauffeur trouvé ! 🚗";
            body = isEnglish ?
              `${driverName}${vehicleInfo} has accepted your ride and ` +
                "is on the way." :
              `${driverName}${vehicleInfo} a accepté votre course et est ` +
                "en route.";
            break;
          }
          case "driver_arrived": {
            const driverName =
              afterData.driverName ||
              (isEnglish ? "Your driver" : "Votre chauffeur");
            title = isEnglish ? "Driver Arrived! 📍" : "Chauffeur arrivé ! 📍";
            body = isEnglish ?
              `${driverName} has arrived at your pickup location.` :
              `${driverName} est arrivé à votre point de départ.`;
            break;
          }
          case "in_progress": {
            title = isEnglish ? "Trip Started 🛣️" : "Course démarrée 🛣️";
            body = isEnglish ?
              "Your ride is underway. Have a safe journey!" :
              "Votre course est en cours. Bonne route !";
            break;
          }
          case "completed": {
            const fare = afterData.fare ?
              `$${Number(afterData.fare).toFixed(2)}` :
              "";
            title = isEnglish ? "Trip Completed 🎉" : "Course terminée 🎉";
            body = fare ?
              (isEnglish ?
                `You have arrived at your destination. Total fare: ${fare}.` :
                `Vous êtes arrivé à destination. Tarif total : ${fare}.`) :
              (isEnglish ?
                "You have arrived at your destination. Thank you for riding!" :
                "Vous êtes arrivé à destination. Merci d'avoir choisi TarikNa !");
            break;
          }
          case "cancelled": {
            const reason = afterData.cancelledReason || afterData.cancelReason;
            title = isEnglish ? "Trip Cancelled ❌" : "Course annulée ❌";
            body = reason ?
              (isEnglish ?
                `Your trip was cancelled: ${reason}` :
                `Votre course a été annulée : ${reason}`) :
              (isEnglish ?
                "Your trip has been cancelled." :
                "Votre course a été annulée.");
            break;
          }
          case "no_drivers_available": {
            title = isEnglish ?
              "No Drivers Available ⚠️" :
              "Aucun chauffeur disponible ⚠️";
            body = isEnglish ?
              "We could not find a nearby driver. Please try again shortly." :
              "Aucun chauffeur disponible à proximité. " +
                "Veuillez réessayer dans un instant.";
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
