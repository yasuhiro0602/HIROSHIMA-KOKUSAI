/* 広島国際大学 MIKATA: Firebase設定（プロジェクト hiroshima-kokusai-mikata、
   a2023001softbank0602@gmail.com で作成・2026-12-27）。
   apiKey〜messagingSenderId は GoogleService-Info.plist（iOSアプリ登録）の
   実値と同一。appId は 2026-12-27 に Firebase コンソールで登録した
   Web アプリ専用の実値（1:402209942828:web:...）。iOS 用 GOOGLE_APP_ID
   （...:ios:...）は流用していない。appId が実値になったため、index.html の
   連携モジュール側ガード（__hkNotConfigured）は連携を有効化する。 */
window.__FIREBASE_CONFIG__ = {
  apiKey: "AIzaSyCVRJPxkZ7MD4GkS69uTd1WvoeE_3GFY0s",
  authDomain: "hiroshima-kokusai-mikata.firebaseapp.com",
  projectId: "hiroshima-kokusai-mikata",
  storageBucket: "hiroshima-kokusai-mikata.firebasestorage.app",
  messagingSenderId: "402209942828",
  appId: "1:402209942828:web:f20068c5903087d3995089"
};
