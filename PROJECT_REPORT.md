# AuthSwap / Decentralized Identity System Report

## 1. Project Summary

AuthSwap is a decentralized digital identity and credential management platform built with Next.js, Ethereum smart contracts, MongoDB, IPFS, and real-time notifications. The project is designed around self-sovereign identity: users connect a wallet, register a role, manage profile data, upload certificates, and participate in privacy-preserving verification flows.

The repository contains the main web application, Solidity contracts, a Hono-based API layer, Prisma models for verification history, and a set of custom hooks/components that connect the UI to blockchain and off-chain services.

## 2. Core Goals

- Decentralized identity registration and role-based access control.
- Certificate issuance, approval, and verification on-chain.
- IPFS-backed storage for certificate metadata and uploaded files.
- Verification workflows that can be triggered without exposing raw private data.
- Real-time verification updates via Pusher.
- Web3 wallet-based authentication and network switching.

## 3. Technology Stack

### Frontend

- Next.js 15 with the App Router.
- React 18 + TypeScript.
- Tailwind CSS and Radix UI components.
- Wagmi, Viem, and Reown AppKit for wallet and chain interaction.
- Sonner for toasts.

### Blockchain

- Solidity smart contracts.
- Hardhat for compilation and deployment.
- Sepolia testnet as the main configured chain.

### Backend and Storage

- Hono API routes mounted inside Next.js.
- Prisma ORM with MongoDB.
- Pusher for real-time event delivery.
- Pinata/IPFS for certificate image and metadata storage.

## 4. Repository Structure

The workspace is organized around these main areas:

- `app/` - Next.js pages and API handlers.
- `components/` - UI and feature components.
- `contracts/` - Solidity smart contracts.
- `hooks/` - Custom React hooks for blockchain, wallet, Pinata, and data access.
- `lib/` - Web3 config, ABI definitions, API helpers, Prisma client, and Pusher config.
- `prisma/` - MongoDB schema.
- `scripts/` and `hardhat.config.js` - contract deployment tooling.

There is also an `expo-app/` folder containing an Expo starter, but it is separate from the main Next.js application.

## 5. User Roles

The main role model comes from `hooks/useUserRole.tsx` and the contract storage layer:

- None - unregistered address.
- User - individual identity holder.
- Authority - government or organizational authority.
- Verifier - service that checks claims against conditions.
- Admin - privileged role with authority approval rights.

Role-based navigation is enforced by `components/RoleProtectedRoute.tsx` and the landing page redirect logic in `app/page.tsx`.

## 6. Main Routes and Screens

### Public and Landing

- `app/page.tsx` - landing page, wallet connection, role detection, registration choices, and redirect logic.
- `app/verify/page.tsx` - public verification page that accepts query parameters and posts verification requests to the API.
- `app/userDetails/page.tsx` - shared user detail display page for encoded data passed in the URL.

### Role Dashboards

- `app/dashboard/page.tsx` - user dashboard for personal profile and certificate management.
- `app/authority/page.tsx` - authority dashboard for reviewing and approving/rejecting certificates.
- `app/verifier/page.tsx` - verifier dashboard for building verification conditions, generating QR links, and viewing verification history.
- `app/admin/page.tsx` - admin dashboard for browsing registered users and roles.

### App Shell

- `app/layout.tsx` - root layout, theme/body setup, Web3 provider, and toaster mounting.

## 7. API Layer

The API is mounted through a catch-all Hono route at `app/api/[[...route]]/route.ts`.

### Route Map

- `GET /api/` - test health response from `routes/index.ts`.
- `GET /api/user/:address` - fetches user data from the registry contract.
- `GET /api/certificates/:address` - fetches user certificates from the registry contract.
- `POST /api/verify` - performs verification checks, stores results in MongoDB, and emits real-time updates.
- `GET /api/verify/history?verifierId=...` - returns recent verification records for a verifier.
- `POST /api/pusher/auth` - Pusher authentication endpoint.

### API Characteristics

- Uses `createPublicClient` from Viem to read blockchain data.
- Uses Prisma to persist verification history and proof rows.
- Uses a shared response format in `lib/api/utils.ts`.
- Includes request timeouts for user and certificate fetches.

## 8. Smart Contract Design

The contract system is centered on a registry and storage pattern.

### `contracts/UserStorage.sol`

Base storage contract defining:

- `Role` enum: `None`, `User`, `Authority`, `Verifier`, `Admin`.
- `CertificateType` enum: currently only `Income`.
- `UserData` struct with name, DOB, gender, physical address, mobile number, role, verification flag, and existence flag.
- `Certificate` struct with user address, certificate ID, issuance date, IPFS hash, type, verification flag, timestamp, and metadata.
- State mappings for users, certificates, authority department, authority location, and a user list.

### `contracts/UserManager.sol`

Handles user registration and profile updates.

- `registerUser(...)` creates a verified user record and pushes the wallet into `userList`.
- `updateUserProfile(...)` updates stored profile fields.
- Emits `UserRegistered` and `UserUpdated` events.

### `contracts/AuthorityManager.sol`

Handles authority registration and admin verification.

- `registerAuthority(...)` creates an authority record.
- `verifyAuthority(address)` marks an authority as verified and is limited by `onlyAdmin`.
- `updateAuthorityDetails(...)` stores department and location.
- The contract stores the deployer as `admin` in its constructor.

### `contracts/CertificateManager.sol`

Handles certificate uploads and approval/rejection events.

- `uploadCertificate(...)` stores a certificate record for the caller.
- `approve(...)` and `reject(...)` emit approval/rejection events.
- Access is limited by `onlyUser` or `onlyAuthority` modifiers.

### `contracts/UserRegistry.sol`

Simple registry wrapper that instantiates the three manager contracts in its constructor.

### `contracts/UserRegistryFacade.sol`

Facade layer that exposes registry-style functions over separate manager contracts.

- Wraps user, authority, and certificate manager interfaces.
- Provides setters for the manager addresses.
- Exposes consolidated read methods such as `getUserData`, `getUserCertificates`, and `getAuthorityInfo`.

## 9. Database Model

Prisma is configured for MongoDB in `prisma/schema.prisma`.

### Collections

- `verifications` - mapped to `VerificationHistory`.
- `verification_proofs` - mapped to `VerificationProof`.

### Stored Data

- Verification request target address.
- Verifier address.
- Timestamp.
- Overall success flag.
- Requested conditions.
- Per-condition results.
- Linked proof rows.

This structure is used by the `/api/verify` route to preserve the history of verification checks.

## 10. Web3 and Runtime Configuration

### Web3 Provider

`lib/middleware/Web3Provider.tsx` wraps the app with:

- Wagmi provider.
- React Query provider.
- A network guard via `NetworkProvider`.
- Reown AppKit modal setup.

### Chain Configuration

`lib/config.tsx` configures:

- Sepolia and Mainnet networks.
- Cookie-based Wagmi storage for SSR.
- `NEXT_PUBLIC_PROJECT_ID` for Reown.

### Network Enforcement

`lib/middleware/NetworkProvider.tsx` prompts the user to switch to Sepolia when connected to the wrong chain.

### Pusher

`lib/pusher.ts` creates:

- A server-side Pusher client.
- A browser Pusher client with `/api/pusher/auth` as the auth endpoint.

## 11. Custom Hooks

### Wallet and Identity

- `hooks/useWalletMiddleware.ts` - reloads the app when the wallet or chain changes.
- `hooks/useUserRole.tsx` - reads the current user role and verification status.
- `hooks/useUser.ts` - reads user data and derives age.
- `hooks/useUserData.ts` - lightweight user data reader.

### Certificates and Users

- `hooks/useCertificates.ts` - reads a single user’s certificates and all users’ certificates.
- `hooks/useAllUsers.ts` - reads all user addresses and then fetches each user’s profile.
- `hooks/usePendingCertificates.ts` - intended for pending certificate lookup.
- `hooks/useUploadCertificate.ts` - intended for certificate upload transactions.

### Transactions and Storage

- `hooks/useTransaction.tsx` - wraps write calls with toast state and transaction receipt handling.
- `hooks/usePinata.ts` - uploads files to Pinata and returns the gateway URL.

## 12. Feature Components

Key components in `components/` include:

- `RegistrationForm.tsx` - role-based registration modal.
- `CertificatesList.tsx` - displays certificates and approval actions.
- `RequestCertificateForm.tsx` - uploads income certificate data and image to Pinata, then writes on-chain.
- `UpdateCertificateForm.tsx` - updates certificate metadata.
- `RoleProtectedRoute.tsx` - route guard by role and verification status.
- `TransactionStatus.tsx` - reusable transaction status banner.

The shared UI primitives live under `components/ui/` and are largely Radix-based.

## 13. Main Workflows

### A. User Registration

1. User connects a wallet on the landing page.
2. The app checks the wallet’s on-chain role via `useUserRole`.
3. If no role exists, the user chooses a role and fills `RegistrationForm`.
4. The form writes to the registry contract through `useTransaction`.
5. On success, the app routes the user to the matching dashboard.

### B. Certificate Upload

1. The user opens `RequestCertificateForm`.
2. An image is uploaded to Pinata through `usePinata`.
3. Metadata is composed locally with amount, currency, timestamp, and image URL.
4. The certificate is submitted on-chain via `uploadCertificate(...)`.
5. The dashboard can later display the record and metadata.

### C. Authority Review

1. An authority signs in and lands on the authority dashboard.
2. The app loads user and certificate data from the registry.
3. Pending certificates are displayed in a review table.
4. Approve/reject actions are sent through contract writes.
5. Processed items are tracked locally in browser storage.

### D. Verification Flow

1. A verifier builds conditions such as age and income.
2. The verifier dashboard generates a verification URL and QR code.
3. The public verify page submits a verification request to `/api/verify`.
4. The API reads chain data, evaluates conditions, generates proof strings, and stores history in MongoDB.
5. Pusher notifies the verifier channel about the new verification record.

### E. Admin Oversight

1. The admin dashboard reads all users.
2. Users are filtered by role.
3. The table shows wallet, name, and role status.

## 14. Architecture Diagram

```mermaid
flowchart TB
  U[User / Verifier / Authority / Admin] --> W[Web3 Wallet]
  W --> N[Next.js Frontend]

  N --> H[Hono API Routes]
  N --> C[Smart Contracts on Sepolia]
  N --> P[Pinata / IPFS]

  H --> C
  H --> M[MongoDB via Prisma]
  H --> S[Pusher Server]

  C --> U1[UserManager]
  C --> A1[AuthorityManager]
  C --> C1[CertificateManager]
  C --> ST[Shared Storage / Registry]

  S --> N
```

## 15. Verification Flow Diagram

```mermaid
sequenceDiagram
  participant V as Verifier
  participant UI as Next.js UI
  participant API as /api/verify
  participant CH as Sepolia Contracts
  participant DB as MongoDB
  participant PS as Pusher

  V->>UI: Configure conditions and submit verification
  UI->>API: POST userAddress, verifierId, conditions
  API->>CH: Read user data and certificates
  API->>API: Evaluate conditions and generate proofs
  API->>DB: Save VerificationHistory and VerificationProofs
  API->>PS: Emit new-verification event
  API-->>UI: Return verification result
```

## 16. Certificate Lifecycle Diagram

```mermaid
flowchart LR
  A[User enters certificate data] --> B[Upload image to Pinata]
  B --> C[Store IPFS gateway URL and metadata]
  C --> D[Call uploadCertificate on-chain]
  D --> E[Certificate stored in contract state]
  E --> F[Authority reviews request]
  F --> G{Approve?}
  G -- Yes --> H[Certificate approved event]
  G -- No --> I[Certificate rejected event]
```

## 17. Build and Deployment

### Scripts

From `package.json`:

- `dev` - Next.js dev server with Turbopack.
- `build` - production build.
- `start` - run the built app.
- `deploy-contract` - deploy contracts to Sepolia via Hardhat.
- `deploy-all` - deploy the full contract set via Hardhat.

### Hardhat

`hardhat.config.js` currently targets Solidity `0.8.28` with optimizer enabled and `viaIR` turned on.

### Next.js

`next.config.ts` enables remote image loading for `gateway.pinata.cloud` and disables type/lint blocking during builds.

## 18. Observed Implementation Gaps

The repository clearly has a working product direction, but several files show inconsistencies between the contracts, ABI, and UI hooks. These are important to mention in a report because they affect runtime correctness.

- `components/RegistrationForm.tsx`, `components/CertificatesList.tsx`, and parts of the dashboards call contract methods such as `registerVerifier`, `mockApproveCertificate`, `mockRejectCertificate`, `updateCertificateMetadata`, and `uploadIncomeCertificate` that are not present in the Solidity contracts shown in `contracts/`.
- `lib/abi/userRegistry.ts` contains many functions and events that do not match the simplified Solidity sources currently present.
- `hooks/useUploadCertificate.ts` returns `isLoading`, but that variable is not defined in the hook body.
- `app/api/[[...route]]/routes/pusherRoute.ts` imports `err` from a relative path that does not match the shared API utility location used elsewhere.
- `app/index.tsx` is empty.
- `secrete.txt` and environment-driven config indicate secrets and keys are expected, so those should not be committed in a public report.

These gaps do not prevent the architecture from being documented, but they are worth calling out as current-state risks.

## 19. What This Project Is Best Described As

This codebase is best described as a decentralized identity and credential verification platform with three layers:

1. On-chain identity and credential state.
2. Off-chain verification history and real-time updates.
3. A role-based Next.js interface that routes users into different workflows.

## 20. Suggested Report Summary Text

If you need a short abstract for a presentation or academic report, this project can be summarized as:

AuthSwap is a decentralized identity system that uses Ethereum smart contracts, IPFS, MongoDB, and a role-based web interface to let users register identities, upload and verify credentials, and perform privacy-preserving verification checks. The system separates responsibilities across users, authorities, verifiers, and admins, while using wallet authentication, real-time updates, and blockchain-backed records to maintain trust without a central identity provider.
