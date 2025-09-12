
'use client';

import {
  collection,
  onSnapshot,
  query,
  where,
  orderBy,
  limit,
  type Unsubscribe,
} from 'firebase/firestore';
import { db } from '../firebase';

export interface Conversation {
  id: string;
  vendorId: string;
  customerId: string;
  customerName: string;
  customerAvatar: string;
  lastMessage: {
    text: string;
    timestamp: any;
    senderId: string;
  };
  unreadCount: number; // Unread count for the vendor
  type: 'Personalized' | 'Corporate';
  lastUpdated: any;
}

/**
 * Gets real-time updates for a vendor's conversations.
 * @param vendorId The ID of the vendor.
 * @param callback Function to call with the updated list of conversations.
 * @returns An unsubscribe function for the real-time listener.
 */
export function onVendorConversationsUpdate(
  vendorId: string,
  callback: (conversations: Conversation[]) => void
): Unsubscribe {
  const conversationsRef = collection(db, 'conversations');
  const q = query(
    conversationsRef,
    where('vendorId', '==', vendorId),
    orderBy('lastUpdated', 'desc')
  );

  const unsubscribe = onSnapshot(
    q,
    (snapshot) => {
      const conversations = snapshot.docs.map(
        (doc) =>
          ({
            id: doc.id,
            ...doc.data(),
          } as Conversation)
      );
      callback(conversations);
    },
    (error) => {
      console.error(
        `Error fetching conversations for vendor ${vendorId}:`,
        error
      );
      callback([]);
    }
  );

  return unsubscribe;
}
