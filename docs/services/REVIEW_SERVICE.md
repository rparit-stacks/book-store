# Review & Rating Service Documentation

## Overview

The Review & Rating Service manages book reviews, ratings, review moderation, and rating aggregation. It uses MongoDB for flexible review content, nested comments, and moderation flags. The service calculates average ratings and provides review analytics.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.review.entity;

public enum ReviewStatus {
    PENDING, APPROVED, REJECTED, FLAGGED
}
```

### ReviewReport Embeddable

```java
package com.bookstore.review.entity;

import jakarta.persistence.Embeddable;
import java.time.LocalDateTime;

@Embeddable
public class ReviewReport {
    private Long userId;
    private String reason;
    private LocalDateTime reportedAt;
    
    // Constructors, getters, and setters
    public ReviewReport() {}
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public LocalDateTime getReportedAt() { return reportedAt; }
    public void setReportedAt(LocalDateTime reportedAt) { this.reportedAt = reportedAt; }
}
```

### ReviewReply Embeddable

```java
package com.bookstore.review.entity;

import jakarta.persistence.Embeddable;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;

@Embeddable
public class ReviewReply {
    private Long userId;
    private String content;
    
    @CreationTimestamp
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public ReviewReply() {}
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### ReviewMetadata Embeddable

```java
package com.bookstore.review.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class ReviewMetadata {
    private String ipAddress;
    private String userAgent;
    
    // Constructors, getters, and setters
    public ReviewMetadata() {}
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }
}
```

### Review Entity

```java
package com.bookstore.review.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "reviews", indexes = {
    @Index(name = "idx_reviews_book_id_created_at", columnList = "book_id, created_at"),
    @Index(name = "idx_reviews_user_id", columnList = "user_id"),
    @Index(name = "idx_reviews_status", columnList = "status"),
    @Index(name = "idx_reviews_rating", columnList = "rating"),
    @Index(name = "idx_reviews_book_status_rating", columnList = "book_id, status, rating"),
    @Index(name = "idx_reviews_book_verified", columnList = "book_id, verified_purchase")
})
public class Review {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", nullable = false, length = 50)
    private String bookId; // Reference to book
    
    @Column(name = "user_id", nullable = false)
    private Long userId; // Reference to user
    
    @Column(name = "rating", nullable = false)
    private Integer rating; // 1-5
    
    @Column(name = "title", length = 255)
    private String title;
    
    @Column(name = "content", columnDefinition = "TEXT")
    private String content; // Review text
    
    @ElementCollection
    @CollectionTable(name = "review_pros", joinColumns = @JoinColumn(name = "review_id"))
    @Column(name = "pro")
    private List<String> pros = new ArrayList<>();
    
    @ElementCollection
    @CollectionTable(name = "review_cons", joinColumns = @JoinColumn(name = "review_id"))
    @Column(name = "con")
    private List<String> cons = new ArrayList<>();
    
    @Column(name = "verified_purchase", nullable = false)
    private Boolean verifiedPurchase = false; // User purchased the book
    
    @Column(name = "helpful_count", nullable = false)
    private Integer helpfulCount = 0; // Number of helpful votes
    
    @ElementCollection
    @CollectionTable(name = "review_likes", joinColumns = @JoinColumn(name = "review_id"))
    @Column(name = "user_id")
    private List<Long> likes = new ArrayList<>(); // User IDs who liked the review
    
    @ElementCollection
    @CollectionTable(name = "review_reports", joinColumns = @JoinColumn(name = "review_id"))
    private List<ReviewReport> reports = new ArrayList<>();
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", length = 20)
    private ReviewStatus status = ReviewStatus.PENDING;
    
    @Column(name = "moderated_by")
    private Long moderatedBy; // Admin/moderator who reviewed
    
    @Column(name = "moderated_at")
    private LocalDateTime moderatedAt;
    
    @Column(name = "moderation_notes", columnDefinition = "TEXT")
    private String moderationNotes;
    
    @ElementCollection
    @CollectionTable(name = "review_replies", joinColumns = @JoinColumn(name = "review_id"))
    private List<ReviewReply> replies = new ArrayList<>();
    
    @ElementCollection
    @CollectionTable(name = "review_images", joinColumns = @JoinColumn(name = "review_id"))
    private List<ImageInfo> images = new ArrayList<>();
    
    @Embedded
    private ReviewMetadata metadata;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Review() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public Integer getRating() { return rating; }
    public void setRating(Integer rating) { this.rating = rating; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    
    public List<String> getPros() { return pros; }
    public void setPros(List<String> pros) { this.pros = pros; }
    
    public List<String> getCons() { return cons; }
    public void setCons(List<String> cons) { this.cons = cons; }
    
    public Boolean getVerifiedPurchase() { return verifiedPurchase; }
    public void setVerifiedPurchase(Boolean verifiedPurchase) { this.verifiedPurchase = verifiedPurchase; }
    
    public Integer getHelpfulCount() { return helpfulCount; }
    public void setHelpfulCount(Integer helpfulCount) { this.helpfulCount = helpfulCount; }
    
    public List<Long> getLikes() { return likes; }
    public void setLikes(List<Long> likes) { this.likes = likes; }
    
    public List<ReviewReport> getReports() { return reports; }
    public void setReports(List<ReviewReport> reports) { this.reports = reports; }
    
    public ReviewStatus getStatus() { return status; }
    public void setStatus(ReviewStatus status) { this.status = status; }
    
    public Long getModeratedBy() { return moderatedBy; }
    public void setModeratedBy(Long moderatedBy) { this.moderatedBy = moderatedBy; }
    
    public LocalDateTime getModeratedAt() { return moderatedAt; }
    public void setModeratedAt(LocalDateTime moderatedAt) { this.moderatedAt = moderatedAt; }
    
    public String getModerationNotes() { return moderationNotes; }
    public void setModerationNotes(String moderationNotes) { this.moderationNotes = moderationNotes; }
    
    public List<ReviewReply> getReplies() { return replies; }
    public void setReplies(List<ReviewReply> replies) { this.replies = replies; }
    
    public List<ImageInfo> getImages() { return images; }
    public void setImages(List<ImageInfo> images) { this.images = images; }
    
    public ReviewMetadata getMetadata() { return metadata; }
    public void setMetadata(ReviewMetadata metadata) { this.metadata = metadata; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### RatingSummary Entity

```java
package com.bookstore.review.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "rating_summaries", indexes = {
    @Index(name = "idx_rating_summaries_book_id", columnList = "book_id", unique = true),
    @Index(name = "idx_rating_summaries_average_rating", columnList = "average_rating")
})
public class RatingSummary {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", unique = true, nullable = false, length = 50)
    private String bookId;
    
    @Column(name = "total_reviews", nullable = false)
    private Integer totalReviews = 0;
    
    @Column(name = "average_rating", precision = 3, scale = 2)
    private Double averageRating; // 0-5
    
    @ElementCollection
    @CollectionTable(name = "rating_distribution", joinColumns = @JoinColumn(name = "rating_summary_id"))
    @MapKeyColumn(name = "rating")
    @Column(name = "count")
    private Map<Integer, Integer> ratingDistribution = new HashMap<>(); // "1": Number, "2": Number, etc.
    
    @Column(name = "verified_purchase_count", nullable = false)
    private Integer verifiedPurchaseCount = 0;
    
    @UpdateTimestamp
    @Column(name = "last_updated", nullable = false)
    private LocalDateTime lastUpdated;
    
    // Constructors, getters, and setters
    public RatingSummary() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Integer getTotalReviews() { return totalReviews; }
    public void setTotalReviews(Integer totalReviews) { this.totalReviews = totalReviews; }
    
    public Double getAverageRating() { return averageRating; }
    public void setAverageRating(Double averageRating) { this.averageRating = averageRating; }
    
    public Map<Integer, Integer> getRatingDistribution() { return ratingDistribution; }
    public void setRatingDistribution(Map<Integer, Integer> ratingDistribution) { this.ratingDistribution = ratingDistribution; }
    
    public Integer getVerifiedPurchaseCount() { return verifiedPurchaseCount; }
    public void setVerifiedPurchaseCount(Integer verifiedPurchaseCount) { this.verifiedPurchaseCount = verifiedPurchaseCount; }
    
    public LocalDateTime getLastUpdated() { return lastUpdated; }
    public void setLastUpdated(LocalDateTime lastUpdated) { this.lastUpdated = lastUpdated; }
}
```

## API Endpoints

### 1. Create Review

**Endpoint**: `POST /api/v1/reviews/books/{bookId}`

**Description**: Create a review for a book.

**Authentication**: Required (API Key)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "rating": 5,
  "title": "Excellent Book!",
  "content": "This is an amazing book. Highly recommended!",
  "pros": [
    "Well written",
    "Engaging plot",
    "Great characters"
  ],
  "cons": [
    "A bit long"
  ],
  "verifiedPurchase": true,
  "images": [
    {
      "url": "https://example.com/review-image.jpg",
      "alt": "Book cover"
    }
  ]
}
```

**Response** (201 Created):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "bookId": "507f1f77bcf86cd799439013",
  "rating": 5,
  "status": "pending",
  "message": "Review submitted successfully. Pending moderation."
}
```

**Review Creation Logic**:
1. Verify user hasn't already reviewed this book
2. Check if user purchased the book (for verified purchase)
3. Create review with "pending" status
4. Update rating summary (async)
5. Send notification to admin for moderation

---

### 2. Get Reviews for Book

**Endpoint**: `GET /api/v1/reviews/books/{bookId}`

**Description**: Get paginated list of reviews for a book.

**Authentication**: Not required

**Path Parameters**:
- `bookId` (string): Book ID

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `rating` (int, optional): Filter by rating (1-5)
- `sort` (string, optional): Sort by ("recent", "helpful", "rating_high", "rating_low")
- `verifiedOnly` (boolean, optional): Show only verified purchases

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439013",
  "ratingSummary": {
    "totalReviews": 120,
    "averageRating": 4.5,
    "ratingDistribution": {
      "1": 2,
      "2": 5,
      "3": 15,
      "4": 40,
      "5": 58
    },
    "verifiedPurchaseCount": 95
  },
  "reviews": [
    {
      "reviewId": "507f1f77bcf86cd799439011",
      "userId": "507f1f77bcf86cd799439012",
      "userName": "John Doe",
      "rating": 5,
      "title": "Excellent Book!",
      "content": "This is an amazing book...",
      "pros": ["Well written", "Engaging plot"],
      "cons": ["A bit long"],
      "verifiedPurchase": true,
      "helpfulCount": 25,
      "likesCount": 20,
      "repliesCount": 3,
      "images": [
        {
          "url": "https://example.com/review-image.jpg",
          "alt": "Book cover"
        }
      ],
      "createdAt": "2025-12-26T18:30:00Z",
      "updatedAt": "2025-12-26T18:30:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 120,
  "totalPages": 6
}
```

---

### 3. Get Review Details

**Endpoint**: `GET /api/v1/reviews/{reviewId}`

**Description**: Get detailed information about a specific review.

**Authentication**: Not required

**Path Parameters**:
- `reviewId` (string): Review ID

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "bookId": "507f1f77bcf86cd799439013",
  "bookTitle": "The Great Book",
  "userId": "507f1f77bcf86cd799439012",
  "userName": "John Doe",
  "rating": 5,
  "title": "Excellent Book!",
  "content": "This is an amazing book. Highly recommended!",
  "pros": [
    "Well written",
    "Engaging plot",
    "Great characters"
  ],
  "cons": [
    "A bit long"
  ],
  "verifiedPurchase": true,
  "helpfulCount": 25,
  "likes": ["507f1f77bcf86cd799439014", "507f1f77bcf86cd799439015"],
  "replies": [
    {
      "userId": "507f1f77bcf86cd799439016",
      "userName": "Jane Smith",
      "content": "I agree!",
      "createdAt": "2025-12-27T10:00:00Z"
    }
  ],
  "images": [
    {
      "url": "https://example.com/review-image.jpg",
      "alt": "Book cover"
    }
  ],
  "status": "approved",
  "createdAt": "2025-12-26T18:30:00Z",
  "updatedAt": "2025-12-26T18:30:00Z"
}
```

---

### 4. Update Review

**Endpoint**: `PUT /api/v1/reviews/{reviewId}`

**Description**: Update own review (owner only).

**Authentication**: Required (API Key)

**Path Parameters**:
- `reviewId` (string): Review ID

**Request Body**:
```json
{
  "rating": 4,
  "title": "Good Book",
  "content": "Updated review content...",
  "pros": ["Well written"],
  "cons": ["A bit long"]
}
```

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "status": "pending",
  "message": "Review updated successfully. Pending re-moderation."
}
```

**Note**: Updated reviews go back to "pending" status for moderation.

---

### 5. Delete Review

**Endpoint**: `DELETE /api/v1/reviews/{reviewId}`

**Description**: Delete a review (owner or admin).

**Authentication**: Required (API Key)

**Path Parameters**:
- `reviewId` (string): Review ID

**Response** (200 OK):
```json
{
  "message": "Review deleted successfully"
}
```

**Delete Logic**:
1. Verify user owns review or has admin role
2. Delete review
3. Recalculate rating summary
4. Update book rating in Catalog Service

---

### 6. Like Review

**Endpoint**: `POST /api/v1/reviews/{reviewId}/like`

**Description**: Like a review (mark as helpful).

**Authentication**: Required (API Key)

**Path Parameters**:
- `reviewId` (string): Review ID

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "liked": true,
  "likesCount": 21,
  "message": "Review liked successfully"
}
```

---

### 7. Unlike Review

**Endpoint**: `DELETE /api/v1/reviews/{reviewId}/like`

**Description**: Remove like from a review.

**Authentication**: Required (API Key)

**Path Parameters**:
- `reviewId` (string): Review ID

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "liked": false,
  "likesCount": 20,
  "message": "Like removed successfully"
}
```

---

### 8. Report Review

**Endpoint**: `POST /api/v1/reviews/{reviewId}/report`

**Description**: Report a review for inappropriate content.

**Authentication**: Required (API Key)

**Path Parameters**:
- `reviewId` (string): Review ID

**Request Body**:
```json
{
  "reason": "spam",
  "details": "This review contains spam content"
}
```

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "reported": true,
  "message": "Review reported successfully. It will be reviewed by moderators."
}
```

**Report Reasons**:
- `spam`: Spam content
- `inappropriate`: Inappropriate language
- `fake`: Fake review
- `off_topic`: Not related to the book
- `other`: Other reason

---

### 9. Get Pending Reviews

**Endpoint**: `GET /api/v1/reviews/pending`

**Description**: Get list of pending reviews awaiting moderation (admin/moderator only).

**Authentication**: Required (API Key with ADMIN or MODERATOR role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `sort` (string, optional): Sort by ("recent", "oldest")

**Response** (200 OK):
```json
{
  "content": [
    {
      "reviewId": "507f1f77bcf86cd799439011",
      "bookId": "507f1f77bcf86cd799439013",
      "bookTitle": "The Great Book",
      "userId": "507f1f77bcf86cd799439012",
      "userName": "John Doe",
      "rating": 5,
      "title": "Excellent Book!",
      "content": "This is an amazing book...",
      "status": "pending",
      "createdAt": "2025-12-26T18:30:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 15,
  "totalPages": 1
}
```

---

### 10. Approve Review

**Endpoint**: `PUT /api/v1/reviews/{reviewId}/approve`

**Description**: Approve a pending review (admin/moderator only).

**Authentication**: Required (API Key with ADMIN or MODERATOR role)

**Path Parameters**:
- `reviewId` (string): Review ID

**Request Body**:
```json
{
  "notes": "Review approved"
}
```

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "status": "approved",
  "message": "Review approved successfully"
}
```

**Approval Logic**:
1. Update review status to "approved"
2. Update rating summary
3. Update book rating in Catalog Service
4. Send notification to reviewer

---

### 11. Reject Review

**Endpoint**: `PUT /api/v1/reviews/{reviewId}/reject`

**Description**: Reject a pending review (admin/moderator only).

**Authentication**: Required (API Key with ADMIN or MODERATOR role)

**Path Parameters**:
- `reviewId` (string): Review ID

**Request Body**:
```json
{
  "reason": "Contains inappropriate content",
  "notes": "Review rejected due to inappropriate language"
}
```

**Response** (200 OK):
```json
{
  "reviewId": "507f1f77bcf86cd799439011",
  "status": "rejected",
  "message": "Review rejected successfully"
}
```

**Rejection Logic**:
1. Update review status to "rejected"
2. Send notification to reviewer with reason
3. Do not update rating summary

---

### 12. Get Rating Summary

**Endpoint**: `GET /api/v1/reviews/books/{bookId}/rating-summary`

**Description**: Get rating summary and statistics for a book.

**Authentication**: Not required

**Path Parameters**:
- `bookId` (string): Book ID

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439013",
  "totalReviews": 120,
  "averageRating": 4.5,
  "ratingDistribution": {
    "1": {
      "count": 2,
      "percentage": 1.67
    },
    "2": {
      "count": 5,
      "percentage": 4.17
    },
    "3": {
      "count": 15,
      "percentage": 12.5
    },
    "4": {
      "count": 40,
      "percentage": 33.33
    },
    "5": {
      "count": 58,
      "percentage": 48.33
    }
  },
  "verifiedPurchaseCount": 95,
  "verifiedPurchasePercentage": 79.17,
  "recentReviewsCount": 10, // Reviews in last 30 days
  "lastUpdated": "2025-12-26T18:30:00Z"
}
```

## Rating Aggregation

### Average Rating Calculation

```javascript
averageRating = (sum of all ratings) / (total number of reviews)
```

### Rating Summary Update

Rating summary is updated:
1. When a new review is approved
2. When a review is deleted
3. When a review rating is updated
4. Periodically via background job

### Background Jobs

- **Rating Aggregation**: Recalculate rating summaries periodically
- **Review Moderation Queue**: Process pending reviews
- **Spam Detection**: Auto-flag potential spam reviews

## Moderation Workflow

```mermaid
stateDiagram-v2
    [*] --> PENDING: Review Created
    PENDING --> APPROVED: Moderator Approves
    PENDING --> REJECTED: Moderator Rejects
    PENDING --> FLAGGED: Auto-flagged/Reported
    FLAGGED --> APPROVED: Moderator Approves
    FLAGGED --> REJECTED: Moderator Rejects
    APPROVED --> [*]
    REJECTED --> [*]
```

## Integration Points

### With Catalog Service

- **Rating Updates**: Update book rating when review is approved
- **Review Count**: Update review count in book metadata

### With Order Service

- **Verified Purchase**: Check if user purchased the book
- **Purchase History**: Validate verified purchase status

### With Auth Service

- **User Information**: Get user details for reviews
- **User Validation**: Verify user exists and is active

## Error Handling

### Common Error Codes

- `REVIEW_NOT_FOUND`: Review not found
- `REVIEW_ALREADY_EXISTS`: User already reviewed this book
- `INVALID_RATING`: Rating must be between 1 and 5
- `UNAUTHORIZED_REVIEW_ACCESS`: User cannot modify this review
- `REVIEW_ALREADY_MODERATED`: Review already moderated

## Performance Optimization

### Caching

- Cache rating summaries (TTL: 5 minutes)
- Cache popular reviews (TTL: 1 hour)
- Invalidate cache on review updates

### Database Optimization

- Indexes on frequently queried fields
- Denormalized rating summaries
- Aggregation pipelines for statistics

## Monitoring

### Metrics

- Reviews per day
- Average rating per book
- Moderation queue size
- Review approval rate
- Helpful vote rate

### Alerts

- High pending review count
- Low review approval rate
- Spam review detection
- Rating calculation errors

