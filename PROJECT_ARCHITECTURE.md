# AyoVendor - Professional Vendor-Client Platform Architecture

## 🏗️ **System Architecture Overview**

### **Core Components**
1. **Vendor App** (`ayogen_vendors_app`) - Business management platform
2. **Client App** (`ayogen_user_app`) - Customer discovery and booking platform
3. **Shared Backend** - Firebase (Firestore, Auth, Storage, Functions)
4. **API Layer** - Firebase Data Connect + Custom Cloud Functions

---

## 📊 **Database Schema Design**

### **Collections Structure**

#### **1. Users Collection**
```json
{
  "users": {
    "userId": {
      "email": "string",
      "phone": "string",
      "userType": "vendor|client",
      "profile": {
        "name": "string",
        "avatar": "string",
        "isVerified": "boolean",
        "createdAt": "timestamp",
        "updatedAt": "timestamp"
      },
      "preferences": {
        "notifications": "boolean",
        "language": "string",
        "theme": "light|dark"
      }
    }
  }
}
```

#### **2. Vendors Collection**
```json
{
  "vendors": {
    "vendorId": {
      "userId": "string",
      "businessInfo": {
        "name": "string",
        "category": "string",
        "description": "string",
        "logo": "string",
        "website": "string",
        "establishedYear": "number"
      },
      "contactInfo": {
        "phone": "string",
        "email": "string",
        "address": {
          "street": "string",
          "city": "string",
          "state": "string",
          "pincode": "string",
          "country": "string",
          "coordinates": {
            "lat": "number",
            "lng": "number"
          }
        }
      },
      "businessHours": {
        "monday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "tuesday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "wednesday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "thursday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "friday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "saturday": {"open": "string", "close": "string", "isOpen": "boolean"},
        "sunday": {"open": "string", "close": "string", "isOpen": "boolean"}
      },
      "verification": {
        "isVerified": "boolean",
        "verificationStatus": "pending|approved|rejected",
        "documents": ["string"],
        "verifiedAt": "timestamp"
      },
      "stats": {
        "totalBookings": "number",
        "totalRevenue": "number",
        "averageRating": "number",
        "totalReviews": "number"
      },
      "settings": {
        "isProfileComplete": "boolean",
        "isActive": "boolean",
        "acceptingBookings": "boolean"
      },
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

#### **3. Portfolio Collection**
```json
{
  "portfolio": {
    "itemId": {
      "vendorId": "string",
      "title": "string",
      "description": "string",
      "category": "string",
      "tags": ["string"],
      "media": {
        "images": ["string"],
        "videos": ["string"],
        "primaryImage": "string"
      },
      "pricing": {
        "basePrice": "number",
        "currency": "string",
        "priceRange": {
          "min": "number",
          "max": "number"
        }
      },
      "availability": {
        "isAvailable": "boolean",
        "availableDates": ["timestamp"],
        "leadTime": "number"
      },
      "metadata": {
        "isPublic": "boolean",
        "isFeatured": "boolean",
        "viewCount": "number",
        "likeCount": "number"
      },
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

#### **4. Events Collection**
```json
{
  "events": {
    "eventId": {
      "vendorId": "string",
      "title": "string",
      "description": "string",
      "category": "string",
      "eventType": "public|private",
      "pricing": {
        "price": "number",
        "currency": "string",
        "discounts": {
          "earlyBird": {"percentage": "number", "validUntil": "timestamp"},
          "group": {"minPeople": "number", "percentage": "number"}
        }
      },
      "schedule": {
        "startDate": "timestamp",
        "endDate": "timestamp",
        "duration": "number",
        "timezone": "string"
      },
      "location": {
        "name": "string",
        "address": "string",
        "coordinates": {"lat": "number", "lng": "number"},
        "isVirtual": "boolean",
        "virtualLink": "string"
      },
      "capacity": {
        "maxCapacity": "number",
        "currentBookings": "number",
        "waitlistEnabled": "boolean"
      },
      "requirements": {
        "ageRestriction": "string",
        "equipment": ["string"],
        "prerequisites": ["string"]
      },
      "status": "draft|published|cancelled|completed",
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

#### **5. Bookings Collection**
```json
{
  "bookings": {
    "bookingId": {
      "clientId": "string",
      "vendorId": "string",
      "eventId": "string",
      "portfolioItemId": "string",
      "bookingType": "event|portfolio",
      "details": {
        "title": "string",
        "description": "string",
        "quantity": "number",
        "specialRequests": "string"
      },
      "pricing": {
        "basePrice": "number",
        "discount": "number",
        "tax": "number",
        "totalAmount": "number",
        "currency": "string"
      },
      "schedule": {
        "preferredDate": "timestamp",
        "alternateDates": ["timestamp"],
        "duration": "number"
      },
      "status": "pending|confirmed|cancelled|completed",
      "payment": {
        "status": "pending|paid|refunded",
        "method": "string",
        "transactionId": "string",
        "paidAt": "timestamp"
      },
      "communication": {
        "messages": ["string"],
        "lastMessageAt": "timestamp"
      },
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

#### **6. Reviews Collection**
```json
{
  "reviews": {
    "reviewId": {
      "clientId": "string",
      "vendorId": "string",
      "bookingId": "string",
      "rating": "number",
      "title": "string",
      "comment": "string",
      "images": ["string"],
      "isVerified": "boolean",
      "helpful": "number",
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

#### **7. Quotations Collection**
```json
{
  "quotations": {
    "quotationId": {
      "clientId": "string",
      "vendorId": "string",
      "type": "event|portfolio",
      "request": {
        "title": "string",
        "description": "string",
        "budget": "number",
        "preferredDate": "timestamp",
        "requirements": ["string"]
      },
      "response": {
        "price": "number",
        "description": "string",
        "validUntil": "timestamp",
        "terms": "string"
      },
      "status": "pending|responded|accepted|rejected|expired",
      "createdAt": "timestamp",
      "updatedAt": "timestamp"
    }
  }
}
```

---

## 🔧 **API Layer Design**

### **Firebase Data Connect Schema**
```graphql
# Queries
type Query {
  # Vendor Queries
  getVendors(filters: VendorFilters): [Vendor!]!
  getVendorById(id: ID!): Vendor
  searchVendors(query: String!, filters: VendorFilters): [Vendor!]!
  
  # Portfolio Queries
  getPortfolioItems(vendorId: ID!, filters: PortfolioFilters): [PortfolioItem!]!
  getFeaturedPortfolioItems(limit: Int): [PortfolioItem!]!
  
  # Event Queries
  getEvents(filters: EventFilters): [Event!]!
  getUpcomingEvents(limit: Int): [Event!]!
  
  # Booking Queries
  getBookings(userId: ID!, type: BookingType): [Booking!]!
  getBookingById(id: ID!): Booking
  
  # Review Queries
  getReviews(vendorId: ID!): [Review!]!
  getReviewStats(vendorId: ID!): ReviewStats
}

# Mutations
type Mutation {
  # Vendor Mutations
  createVendor(input: CreateVendorInput!): Vendor!
  updateVendor(id: ID!, input: UpdateVendorInput!): Vendor!
  
  # Portfolio Mutations
  createPortfolioItem(input: CreatePortfolioInput!): PortfolioItem!
  updatePortfolioItem(id: ID!, input: UpdatePortfolioInput!): PortfolioItem!
  deletePortfolioItem(id: ID!): Boolean!
  
  # Event Mutations
  createEvent(input: CreateEventInput!): Event!
  updateEvent(id: ID!, input: UpdateEventInput!): Event!
  publishEvent(id: ID!): Event!
  
  # Booking Mutations
  createBooking(input: CreateBookingInput!): Booking!
  updateBookingStatus(id: ID!, status: BookingStatus!): Booking!
  cancelBooking(id: ID!, reason: String): Booking!
  
  # Review Mutations
  createReview(input: CreateReviewInput!): Review!
  updateReview(id: ID!, input: UpdateReviewInput!): Review!
  
  # Quotation Mutations
  createQuotationRequest(input: CreateQuotationInput!): Quotation!
  respondToQuotation(id: ID!, input: QuotationResponseInput!): Quotation!
}
```

---

## 🏛️ **Shared Models Architecture**

### **Core Models**
- `User` - Base user model
- `Vendor` - Extended vendor model
- `Client` - Extended client model
- `PortfolioItem` - Portfolio/work samples
- `Event` - Events and services
- `Booking` - Booking management
- `Review` - Rating and feedback
- `Quotation` - Quote requests/responses

### **Utility Models**
- `Address` - Location information
- `Pricing` - Price and currency handling
- `Media` - Image/video management
- `Schedule` - Time and date handling
- `Contact` - Communication details

---

## 🔐 **Security Rules Architecture**

### **Firestore Security Rules**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Vendors can read/write their own vendor data
    match /vendors/{vendorId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Portfolio items are readable by all, writable by owner
    match /portfolio/{itemId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.vendorId;
    }
    
    // Events are readable by all, writable by owner
    match /events/{eventId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.vendorId;
    }
    
    // Bookings are readable by client and vendor
    match /bookings/{bookingId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.clientId || 
         request.auth.uid == resource.data.vendorId);
    }
    
    // Reviews are readable by all, writable by client
    match /reviews/{reviewId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.clientId;
    }
  }
}
```

---

## 📱 **App Integration Points**

### **Vendor App → Client App**
1. **Portfolio Publishing** - Vendors publish work to client discovery
2. **Event Management** - Vendors create events for client booking
3. **Booking Management** - Vendors manage client bookings
4. **Review Responses** - Vendors respond to client reviews

### **Client App → Vendor App**
1. **Discovery** - Clients discover vendor portfolios and events
2. **Booking Requests** - Clients request bookings from vendors
3. **Quotation Requests** - Clients request quotes from vendors
4. **Reviews** - Clients review vendor services

---

## 🚀 **Deployment Strategy**

### **Phase 1: Core Infrastructure**
- [x] Firebase setup and configuration
- [x] Basic app structure and navigation
- [x] Authentication system
- [ ] Database schema implementation
- [ ] Security rules deployment

### **Phase 2: Vendor Features**
- [x] Vendor registration and profile management
- [x] Portfolio management system
- [x] Event management system
- [ ] Analytics and reporting
- [ ] Payment integration

### **Phase 3: Client Features**
- [x] Client app foundation
- [ ] Vendor discovery and search
- [ ] Booking and quotation system
- [ ] Review and rating system
- [ ] Payment processing

### **Phase 4: Integration & Optimization**
- [ ] Real-time notifications
- [ ] Advanced analytics
- [ ] Performance optimization
- [ ] Testing and quality assurance

---

## 📊 **Performance Considerations**

### **Database Optimization**
- Proper indexing for search queries
- Pagination for large datasets
- Caching strategies for frequently accessed data
- Data aggregation for analytics

### **App Performance**
- Lazy loading for images and videos
- Efficient state management
- Background sync for offline support
- Memory optimization for large datasets

---

## 🔄 **Real-time Features**

### **WebSocket Integration**
- Live booking updates
- Real-time chat between vendors and clients
- Instant notification delivery
- Live event status updates

---

## 📈 **Analytics & Monitoring**

### **Key Metrics**
- User engagement and retention
- Booking conversion rates
- Revenue tracking
- Performance monitoring
- Error tracking and debugging

---

*Last Updated: December 2024*
*Version: 1.0.0*
