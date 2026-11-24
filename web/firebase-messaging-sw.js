importScripts("https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDlz_40RGfqHj4B31XSESbG45Kr4-4QTYM",
  authDomain: "golf-club-advisors.firebaseapp.com",
  projectId: "golf-club-advisors",
  storageBucket: "golf-club-advisors.firebasestorage.app",
  messagingSenderId: "760318072598",
  appId: "1:760318072598:web:4730d0728525d4c3cc2237",
  measurementId: "G-EXF1WLH92N",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notificationTitle = payload.notification?.title || "Golf Club Advisor";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: "/icons/Icon-192.png",
    data: payload.data || {},
  };
  self.registration.showNotification(notificationTitle, notificationOptions);
});
