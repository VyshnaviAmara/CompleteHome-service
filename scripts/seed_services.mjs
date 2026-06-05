/**
 * Seeds the Firestore `services` collection with sample home services.
 * Run: npm install && node seed_services.mjs
 */
import { initializeApp } from 'firebase/app';
import { doc, getFirestore, setDoc } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: 'AIzaSyCMDqC6sI4ubqMb2TjohLWMIzQMsGAgRAM',
  authDomain: 'home-services-6b918.firebaseapp.com',
  projectId: 'home-services-6b918',
  storageBucket: 'home-services-6b918.firebasestorage.app',
  messagingSenderId: '699042765705',
  appId: '1:699042765705:web:539c5f5678ce4e0b1e9f58',
};

const sampleServices = [
  {
    id: 'sample-house-cleaning',
    name: 'House Cleaning',
    description:
      'Regular home cleaning for living room, bedroom, and kitchen surfaces including dusting, mopping, and trash removal.',
    category: 'Cleaning',
    price: 799,
    duration: '2 hours',
    imageUrl:
      'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800',
    status: 'active',
  },
  {
    id: 'sample-deep-cleaning',
    name: 'Deep Cleaning',
    description:
      'Intensive deep clean for 2 BHK homes covering floors, kitchen grease, bathroom tiles, and hard-to-reach areas.',
    category: 'Cleaning',
    price: 1499,
    duration: '4 hours',
    imageUrl:
      'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800',
    status: 'active',
  },
  {
    id: 'sample-bathroom-cleaning',
    name: 'Bathroom Cleaning',
    description:
      'Sanitization of bathroom tiles, WC, washbasin, shower area, and exhaust fan with anti-bacterial products.',
    category: 'Cleaning',
    price: 499,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1620626011761-996317b8d101?w=800',
    status: 'active',
  },
  {
    id: 'sample-pipe-leak-repair',
    name: 'Pipe Leak Repair',
    description:
      'Diagnosis and repair of visible pipe leaks under sinks, in bathrooms, or utility areas with sealant or section replacement.',
    category: 'Plumbing',
    price: 799,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1585704032915-84e3d7b3d5c9?w=800',
    status: 'active',
  },
  {
    id: 'sample-tap-installation',
    name: 'Tap Installation',
    description:
      'Installation or replacement of kitchen/bathroom taps and mixers including washer fitting and leak check.',
    category: 'Plumbing',
    price: 499,
    duration: '45 mins',
    imageUrl:
      'https://images.unsplash.com/photo-1607472586893-edb57bdc1274?w=800',
    status: 'active',
  },
  {
    id: 'sample-wiring-repair',
    name: 'Wiring Repair',
    description:
      'Fix faulty wiring, loose connections, and tripping issues for lights, fans, or power points with safety inspection.',
    category: 'Electrical',
    price: 999,
    duration: '1.5 hours',
    imageUrl:
      'https://images.unsplash.com/photo-1473346468763-4a2f8c9a0c0b?w=800',
    status: 'active',
  },
  {
    id: 'sample-fan-installation',
    name: 'Fan Installation',
    description:
      'Ceiling fan installation or replacement with balancing, mounting, and wiring verification.',
    category: 'Electrical',
    price: 499,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800',
    status: 'active',
  },
  {
    id: 'sample-ac-repair',
    name: 'AC Repair',
    description:
      'Split AC troubleshooting for cooling issues, unusual noise, water leakage, and remote/sensor faults.',
    category: 'HVAC',
    price: 799,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?w=800',
    status: 'active',
  },
  {
    id: 'sample-ac-deep-cleaning',
    name: 'AC Deep Cleaning',
    description:
      'Foam-jet deep cleaning of indoor unit, filter wash, coil cleaning, and drain pipe flush for split AC.',
    category: 'HVAC',
    price: 999,
    duration: '1.5 hours',
    imageUrl:
      'https://images.unsplash.com/photo-1631545806609-65f5c0a2a5a0?w=800',
    status: 'active',
  },
  {
    id: 'sample-interior-painting',
    name: 'Interior Painting',
    description:
      'Single-room interior painting with surface prep, putty touch-up, and two coats of premium emulsion paint.',
    category: 'Painting',
    price: 1499,
    duration: '6 hours',
    imageUrl:
      'https://images.unsplash.com/photo-1562259949-e8e7689d782d?w=800',
    status: 'active',
  },
  {
    id: 'sample-pest-control',
    name: 'General Pest Control',
    description:
      'Gel and spray treatment for cockroaches, ants, and common household pests with 30-day service warranty.',
    category: 'Pest Control',
    price: 999,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1530836369250-ef72a3f5cda?w=800',
    status: 'active',
  },
  {
    id: 'sample-washing-machine-repair',
    name: 'Washing Machine Repair',
    description:
      'Diagnosis and repair for front-load and top-load washing machines — drainage, spin, motor, and panel issues.',
    category: 'Other',
    price: 799,
    duration: '1 hour',
    imageUrl:
      'https://images.unsplash.com/photo-1626806770312-66c8aa2a2247?w=800',
    status: 'active',
  },
];

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

console.log(`Seeding ${sampleServices.length} services to Firestore (project: ${firebaseConfig.projectId})...`);

for (const service of sampleServices) {
  const { id, ...data } = service;
  await setDoc(doc(db, 'services', id), { id, ...data });
  console.log(`  ✓ ${id} — ${service.name}`);
}

console.log('Done.');
