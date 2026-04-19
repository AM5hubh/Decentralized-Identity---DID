import Pusher from "pusher";
import PusherClient from "pusher-js";

let pusherServerInstance: Pusher | null = null;
let pusherClientInstance: PusherClient | null = null;

export const pusherServer = {
  get instance() {
    if (!pusherServerInstance) {
      const appId = process.env.PUSHER_APP_ID;
      const key = process.env.NEXT_PUBLIC_PUSHER_KEY;
      const secret = process.env.PUSHER_SECRET;
      const cluster = process.env.NEXT_PUBLIC_PUSHER_CLUSTER;

      if (!appId || !key || !secret || !cluster) {
        throw new Error(
          "Pusher server environment variables are not configured. Please set PUSHER_APP_ID, NEXT_PUBLIC_PUSHER_KEY, PUSHER_SECRET, and NEXT_PUBLIC_PUSHER_CLUSTER.",
        );
      }

      pusherServerInstance = new Pusher({
        appId,
        key,
        secret,
        cluster,
        useTLS: true,
      });
    }
    return pusherServerInstance;
  },
};

export const pusherClient = {
  get instance() {
    if (!pusherClientInstance) {
      const key = process.env.NEXT_PUBLIC_PUSHER_KEY;
      const cluster = process.env.NEXT_PUBLIC_PUSHER_CLUSTER;

      if (!key || !cluster) {
        throw new Error(
          "Pusher client environment variables are not configured. Please set NEXT_PUBLIC_PUSHER_KEY and NEXT_PUBLIC_PUSHER_CLUSTER.",
        );
      }

      pusherClientInstance = new PusherClient(key, {
        cluster,
        authEndpoint: "/api/pusher/auth",
      });
    }
    return pusherClientInstance;
  },
};
