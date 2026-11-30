# **Online Bazar Architecture Documentation**

# **Technical Specification & System Design Guidelines**

This document contains the complete structural and architectural specifications for the **Online Bazar** Multi-Vendor E-Commerce MVP platform.

---

## **1. Project Overview**

* **App Name:** Online Bazar  
* **Model:** Multi-Vendor E-Commerce Marketplace (MVP)  
* **Platform:** Android & iOS (Flutter)  
* **Core Objective:** A scalable marketplace connecting local sellers with customers, governed by a central Super Admin with full fraud-control and monitoring capabilities.

---

## **2. Technology Stack**

| Layer | Component / Tool | Usage Scope |
| :---- | :---- | :---- |
| **Frontend Platform** | Flutter | Cross-platform mobile development (Android & iOS) |
| **State Management** | Bloc (Business Logic Component) | Event-driven application state & flow handling |
| **Backend & Database** | Supabase | PostgreSQL database, Authentication engine, Row-Level Security |
| **Storage Asset Host** | Supabase Storage Buckets | Product imagery management and public asset resolution (`image_url`) |
| **UI/UX Design Engine** | Stitch (via Google Antigravity AI) | Design systemic layout and structural component import |
| **Payment Gateway** | SSLCommerz | Bangladeshi local payment infrastructure integration |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | Real-time push messaging and notification handling |

---

## **3. User Roles & Permissions**

### **A. Customer (Buyer)**

* **Authentication:** Sign up/Log in via **Gmail (Google Sign-In)** or Email/Password.  
* **Browsing:** View products, search, and filter by categories.  
* **Purchasing:** Add items to Cart, proceed to checkout, and pay via SSLCommerz.  
* **Tracking:** View personal order history and track live order status (`Pending` → `Processing` → `Shipped` → `Delivered`).  
* **Profile:** Manage delivery addresses and profile details.

### **B. Seller (Vendor)**

* **Onboarding:** Apply for a seller account via Gmail/Email (requires Admin approval to become active).  
* **Product Upload Flow:** Use the app's "Add Product" form to pick images and write details. Images upload to Supabase Storage, and the returned public URL saves to the database.  
* **Shop Management:** Edit and delete their own products (images, price, stock).  
* **Order Fulfillment:** View orders placed *only* for their products and update the specific delivery status.  
* **Dashboard:** Track personal shop sales, pending orders, and payout status.

### **C. Super Admin (Platform Owner)**

* **Master Dashboard:** Overview of total sales, total active users, and total orders across the platform.  
* **Vendor Management:** Approve new seller accounts or reject them.  
* **Fraud Control:** Can toggle `is_blocked = true` for any Customer or Seller. Blocked users are instantly logged out and prevented from accessing the app.  
* **Global Oversight:** Access to view all products, all orders, and all transaction histories.

---

## **4. Core System Logic & Security**

* **Role-Based Access Control (RBAC):** During login, the Bloc state manager checks the user's `role` (`customer`, `seller`, `admin`). Based on this, the app routes the user to the correct UI.  
* **Account Suspension Logic:** Every database call and login event checks the `is_blocked` boolean. If true, the session is terminated immediately.  
* **Row Level Security (RLS) in Supabase:**  
  * *Customers* can only read/write their own cart and order data.  
  * *Sellers* can only edit their own products and view orders linked to their `shop_id`.  
  * *Admins* bypass RLS to read/write all data.

---

## **5. Database Architecture**

### **Storage Buckets**

* `product-images`: Public read access, authenticated upload policy restricted to verified sellers and admins.

### **PostgreSQL Tables & Field Definitions**

#### **`users`**

| Field Name | Type | Description / Attributes |
| :---- | :---- | :---- |
| `id` | UUID | Primary Key (Matches Supabase Auth UID) |
| `name` | Text | User full name |
| `email` | Text | Unique identifier |
| `role` | Text | Enum: `customer`, `seller`, `admin` |
| `is_blocked` | Boolean | Fraud mitigation flag (Default: `false`) |
| `created_at` | Timestamp | Account creation timestamp |

#### **`shops`**

| Field Name | Type | Description / Attributes |
| :---- | :---- | :---- |
| `id` | UUID | Primary Key |
| `seller_id` | UUID | Foreign Key -> `users.id` |
| `shop_name` | Text | Display name of the vendor store |
| `status` | Text | Enum: `pending`, `approved` |

#### **`products`**

| Field Name | Type | Description / Attributes |
| :---- | :---- | :---- |
| `id` | UUID | Primary Key |
| `shop_id` | UUID | Foreign Key -> `shops.id` |
| `title` | Text | Product title |
| `description` | Text | Product detail body |
| `price` | Numeric | Unit price |
| `stock` | Integer | Available inventory count |
| `image_url` | Text | Resolved URL from Supabase Storage |

#### **`orders`**

| Field Name | Type | Description / Attributes |
| :---- | :---- | :---- |
| `id` | UUID | Primary Key |
| `customer_id` | UUID | Foreign Key -> `users.id` |
| `total_amount` | Numeric | Grand total of order checkout |
| `payment_status` | Text | Enum: `pending`, `paid`, `failed` |
| `shipping_address` | Text | Customer destination address |

#### **`order_items`**

| Field Name | Type | Description / Attributes |
| :---- | :---- | :---- |
| `id` | UUID | Primary Key |
| `order_id` | UUID | Foreign Key -> `orders.id` |
| `product_id` | UUID | Foreign Key -> `products.id` |
| `shop_id` | UUID | Foreign Key -> `shops.id` |
| `quantity` | Integer | Quantity ordered |
| `delivery_status` | Text | Enum: `pending`, `processing`, `shipped`, `delivered` |
