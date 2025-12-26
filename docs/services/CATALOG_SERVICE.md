# Catalog/Book Service Documentation

## Overview

The Catalog/Book Service manages the book catalog, including books, authors, and categories. It uses MongoDB for flexible schema storage to accommodate varying book attributes and metadata. The service also prepares data for search indexing.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.catalog.entity;

public enum BookFormat {
    HARDCOVER, PAPERBACK, EBOOK, AUDIOBOOK
}

public enum StockStatus {
    IN_STOCK, OUT_OF_STOCK, PRE_ORDER
}

public enum BookStatus {
    DRAFT, PENDING_APPROVAL, APPROVED, REJECTED
}
```

### ImageInfo Embeddable

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.Embeddable;
import java.time.LocalDateTime;

@Embeddable
public class ImageInfo {
    private String url;
    private String alt;
    private Boolean isPrimary;
    private LocalDateTime uploadedAt;
    
    // Constructors, getters, and setters
    public ImageInfo() {}
    
    public String getUrl() { return url; }
    public void setUrl(String url) { this.url = url; }
    
    public String getAlt() { return alt; }
    public void setAlt(String alt) { this.alt = alt; }
    
    public Boolean getIsPrimary() { return isPrimary; }
    public void setIsPrimary(Boolean isPrimary) { this.isPrimary = isPrimary; }
    
    public LocalDateTime getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(LocalDateTime uploadedAt) { this.uploadedAt = uploadedAt; }
}
```

### RatingInfo Embeddable

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class RatingInfo {
    private Double average; // Average rating (0-5)
    private Integer count; // Total number of ratings
    
    // Constructors, getters, and setters
    public RatingInfo() {}
    
    public Double getAverage() { return average; }
    public void setAverage(Double average) { this.average = average; }
    
    public Integer getCount() { return count; }
    public void setCount(Integer count) { this.count = count; }
}
```

### Dimensions Embeddable

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class Dimensions {
    private Double length;
    private Double width;
    private Double height;
    
    // Constructors, getters, and setters
    public Dimensions() {}
    
    public Double getLength() { return length; }
    public void setLength(Double length) { this.length = length; }
    
    public Double getWidth() { return width; }
    public void setWidth(Double width) { this.width = width; }
    
    public Double getHeight() { return height; }
    public void setHeight(Double height) { this.height = height; }
}
```

### BookMetadata Embeddable

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class BookMetadata {
    private Double weight; // in grams
    private Dimensions dimensions;
    private String edition;
    private Integer volume;
    
    // Constructors, getters, and setters
    public BookMetadata() {}
    
    public Double getWeight() { return weight; }
    public void setWeight(Double weight) { this.weight = weight; }
    
    public Dimensions getDimensions() { return dimensions; }
    public void setDimensions(Dimensions dimensions) { this.dimensions = dimensions; }
    
    public String getEdition() { return edition; }
    public void setEdition(String edition) { this.edition = edition; }
    
    public Integer getVolume() { return volume; }
    public void setVolume(Integer volume) { this.volume = volume; }
}
```

### SocialMedia Embeddable

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class SocialMedia {
    private String twitter;
    private String facebook;
    private String instagram;
    
    // Constructors, getters, and setters
    public SocialMedia() {}
    
    public String getTwitter() { return twitter; }
    public void setTwitter(String twitter) { this.twitter = twitter; }
    
    public String getFacebook() { return facebook; }
    public void setFacebook(String facebook) { this.facebook = facebook; }
    
    public String getInstagram() { return instagram; }
    public void setInstagram(String instagram) { this.instagram = instagram; }
}
```

### Book Entity

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "books", indexes = {
    @Index(name = "idx_books_isbn", columnList = "isbn", unique = true),
    @Index(name = "idx_books_seller_id", columnList = "seller_id"),
    @Index(name = "idx_books_status", columnList = "status"),
    @Index(name = "idx_books_price", columnList = "price")
})
public class Book {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "isbn", unique = true, nullable = false, length = 13)
    private String isbn; // Unique ISBN-13
    
    @Column(name = "title", nullable = false, length = 255)
    private String title;
    
    @Column(name = "subtitle", length = 255)
    private String subtitle;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "book_authors",
        joinColumns = @JoinColumn(name = "book_id"),
        inverseJoinColumns = @JoinColumn(name = "author_id")
    )
    private List<Author> authors = new ArrayList<>();
    
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "book_categories",
        joinColumns = @JoinColumn(name = "book_id"),
        inverseJoinColumns = @JoinColumn(name = "category_id")
    )
    private List<Category> categories = new ArrayList<>();
    
    @Column(name = "publisher", length = 255)
    private String publisher;
    
    @Column(name = "publication_date")
    private LocalDate publicationDate;
    
    @Column(name = "language", length = 50)
    private String language;
    
    @Column(name = "pages")
    private Integer pages;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "format", length = 20)
    private BookFormat format;
    
    @Column(name = "price", precision = 10, scale = 2)
    private BigDecimal price; // Current price
    
    @Column(name = "original_price", precision = 10, scale = 2)
    private BigDecimal originalPrice; // Original price before discount
    
    @Column(name = "discount")
    private Double discount; // Discount percentage
    
    @Enumerated(EnumType.STRING)
    @Column(name = "stock_status", length = 20)
    private StockStatus stockStatus;
    
    @ElementCollection
    @CollectionTable(name = "book_images", joinColumns = @JoinColumn(name = "book_id"))
    private List<ImageInfo> images = new ArrayList<>();
    
    @ElementCollection
    @CollectionTable(name = "book_search_keywords", joinColumns = @JoinColumn(name = "book_id"))
    @Column(name = "keyword")
    private List<String> searchKeywords = new ArrayList<>();
    
    @ElementCollection
    @CollectionTable(name = "book_tags", joinColumns = @JoinColumn(name = "book_id"))
    @Column(name = "tag")
    private List<String> tags = new ArrayList<>();
    
    @Embedded
    private RatingInfo rating;
    
    @Column(name = "seller_id")
    private Long sellerId; // Reference to user (seller)
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", length = 20)
    private BookStatus status;
    
    @Column(name = "approved_by")
    private Long approvedBy; // Admin who approved
    
    @Column(name = "approved_at")
    private LocalDateTime approvedAt;
    
    @Embedded
    private BookMetadata metadata;
    
    @Column(name = "created_by")
    private Long createdBy;
    
    @Column(name = "updated_by")
    private Long updatedBy;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Book() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getSubtitle() { return subtitle; }
    public void setSubtitle(String subtitle) { this.subtitle = subtitle; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public List<Author> getAuthors() { return authors; }
    public void setAuthors(List<Author> authors) { this.authors = authors; }
    
    public List<Category> getCategories() { return categories; }
    public void setCategories(List<Category> categories) { this.categories = categories; }
    
    public String getPublisher() { return publisher; }
    public void setPublisher(String publisher) { this.publisher = publisher; }
    
    public LocalDate getPublicationDate() { return publicationDate; }
    public void setPublicationDate(LocalDate publicationDate) { this.publicationDate = publicationDate; }
    
    public String getLanguage() { return language; }
    public void setLanguage(String language) { this.language = language; }
    
    public Integer getPages() { return pages; }
    public void setPages(Integer pages) { this.pages = pages; }
    
    public BookFormat getFormat() { return format; }
    public void setFormat(BookFormat format) { this.format = format; }
    
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    
    public BigDecimal getOriginalPrice() { return originalPrice; }
    public void setOriginalPrice(BigDecimal originalPrice) { this.originalPrice = originalPrice; }
    
    public Double getDiscount() { return discount; }
    public void setDiscount(Double discount) { this.discount = discount; }
    
    public StockStatus getStockStatus() { return stockStatus; }
    public void setStockStatus(StockStatus stockStatus) { this.stockStatus = stockStatus; }
    
    public List<ImageInfo> getImages() { return images; }
    public void setImages(List<ImageInfo> images) { this.images = images; }
    
    public List<String> getSearchKeywords() { return searchKeywords; }
    public void setSearchKeywords(List<String> searchKeywords) { this.searchKeywords = searchKeywords; }
    
    public List<String> getTags() { return tags; }
    public void setTags(List<String> tags) { this.tags = tags; }
    
    public RatingInfo getRating() { return rating; }
    public void setRating(RatingInfo rating) { this.rating = rating; }
    
    public Long getSellerId() { return sellerId; }
    public void setSellerId(Long sellerId) { this.sellerId = sellerId; }
    
    public BookStatus getStatus() { return status; }
    public void setStatus(BookStatus status) { this.status = status; }
    
    public Long getApprovedBy() { return approvedBy; }
    public void setApprovedBy(Long approvedBy) { this.approvedBy = approvedBy; }
    
    public LocalDateTime getApprovedAt() { return approvedAt; }
    public void setApprovedAt(LocalDateTime approvedAt) { this.approvedAt = approvedAt; }
    
    public BookMetadata getMetadata() { return metadata; }
    public void setMetadata(BookMetadata metadata) { this.metadata = metadata; }
    
    public Long getCreatedBy() { return createdBy; }
    public void setCreatedBy(Long createdBy) { this.createdBy = createdBy; }
    
    public Long getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(Long updatedBy) { this.updatedBy = updatedBy; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Author Entity

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "authors", indexes = {
    @Index(name = "idx_authors_last_name_first_name", columnList = "last_name, first_name")
})
public class Author {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "first_name", length = 100)
    private String firstName;
    
    @Column(name = "last_name", length = 100)
    private String lastName;
    
    @Column(name = "full_name", length = 200)
    private String fullName; // Computed: firstName + " " + lastName
    
    @Column(name = "bio", columnDefinition = "TEXT")
    private String bio;
    
    @Column(name = "date_of_birth")
    private LocalDate dateOfBirth;
    
    @Column(name = "date_of_death")
    private LocalDate dateOfDeath; // Optional
    
    @Column(name = "nationality", length = 100)
    private String nationality;
    
    @Embedded
    private ImageInfo image;
    
    @Column(name = "website", length = 255)
    private String website;
    
    @Embedded
    private SocialMedia socialMedia;
    
    @ManyToMany(mappedBy = "authors")
    private List<Book> books = new ArrayList<>();
    
    @Column(name = "book_count")
    private Integer bookCount; // Total number of books
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Author() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    
    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }
    
    public LocalDate getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    
    public LocalDate getDateOfDeath() { return dateOfDeath; }
    public void setDateOfDeath(LocalDate dateOfDeath) { this.dateOfDeath = dateOfDeath; }
    
    public String getNationality() { return nationality; }
    public void setNationality(String nationality) { this.nationality = nationality; }
    
    public ImageInfo getImage() { return image; }
    public void setImage(ImageInfo image) { this.image = image; }
    
    public String getWebsite() { return website; }
    public void setWebsite(String website) { this.website = website; }
    
    public SocialMedia getSocialMedia() { return socialMedia; }
    public void setSocialMedia(SocialMedia socialMedia) { this.socialMedia = socialMedia; }
    
    public List<Book> getBooks() { return books; }
    public void setBooks(List<Book> books) { this.books = books; }
    
    public Integer getBookCount() { return bookCount; }
    public void setBookCount(Integer bookCount) { this.bookCount = bookCount; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Category Entity

```java
package com.bookstore.catalog.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "categories", indexes = {
    @Index(name = "idx_categories_name", columnList = "name", unique = true),
    @Index(name = "idx_categories_slug", columnList = "slug", unique = true),
    @Index(name = "idx_categories_parent_id", columnList = "parent_id"),
    @Index(name = "idx_categories_is_active_display_order", columnList = "is_active, display_order")
})
public class Category {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "name", unique = true, nullable = false, length = 100)
    private String name; // Required, unique
    
    @Column(name = "slug", unique = true, nullable = false, length = 100)
    private String slug; // URL-friendly name
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Category parent; // For hierarchical categories
    
    @OneToMany(mappedBy = "parent", cascade = CascadeType.ALL)
    private List<Category> children = new ArrayList<>();
    
    @Embedded
    private ImageInfo image;
    
    @Column(name = "display_order")
    private Integer displayOrder; // For sorting
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @ManyToMany(mappedBy = "categories")
    private List<Book> books = new ArrayList<>();
    
    @Column(name = "book_count")
    private Integer bookCount; // Total number of books in category
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Category() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getSlug() { return slug; }
    public void setSlug(String slug) { this.slug = slug; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public Category getParent() { return parent; }
    public void setParent(Category parent) { this.parent = parent; }
    
    public List<Category> getChildren() { return children; }
    public void setChildren(List<Category> children) { this.children = children; }
    
    public ImageInfo getImage() { return image; }
    public void setImage(ImageInfo image) { this.image = image; }
    
    public Integer getDisplayOrder() { return displayOrder; }
    public void setDisplayOrder(Integer displayOrder) { this.displayOrder = displayOrder; }
    
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
    
    public List<Book> getBooks() { return books; }
    public void setBooks(List<Book> books) { this.books = books; }
    
    public Integer getBookCount() { return bookCount; }
    public void setBookCount(Integer bookCount) { this.bookCount = bookCount; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

## API Endpoints

### Books Endpoints

#### 1. List Books

**Endpoint**: `GET /api/v1/books`

**Description**: Get paginated list of books with optional filters.

**Authentication**: Not required (some filters may require authentication)

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `category` (string, optional): Filter by category ID
- `author` (string, optional): Filter by author ID
- `minPrice` (decimal, optional): Minimum price
- `maxPrice` (decimal, optional): Maximum price
- `format` (string, optional): Filter by format
- `status` (string, optional): Filter by stock status
- `sort` (string, optional): Sort field (price, rating, date, title)
- `order` (string, optional): Sort order (asc, desc)

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "507f1f77bcf86cd799439011",
      "isbn": "9780123456789",
      "title": "The Great Book",
      "subtitle": "A Comprehensive Guide",
      "description": "Book description...",
      "authors": [
        {
          "id": "507f1f77bcf86cd799439012",
          "fullName": "John Author"
        }
      ],
      "categories": [
        {
          "id": "507f1f77bcf86cd799439013",
          "name": "Fiction"
        }
      ],
      "price": 29.99,
      "originalPrice": 39.99,
      "discount": 25,
      "images": [
        {
          "url": "https://example.com/image.jpg",
          "alt": "Book cover",
          "isPrimary": true
        }
      ],
      "rating": {
        "average": 4.5,
        "count": 120
      },
      "stockStatus": "in_stock"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 150,
  "totalPages": 8
}
```

---

#### 2. Get Book Details

**Endpoint**: `GET /api/v1/books/{bookId}`

**Description**: Get detailed information about a specific book.

**Authentication**: Not required

**Path Parameters**:
- `bookId` (string): Book ID (MongoDB ObjectId)

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439011",
  "isbn": "9780123456789",
  "title": "The Great Book",
  "subtitle": "A Comprehensive Guide",
  "description": "Full book description...",
  "authors": [
    {
      "id": "507f1f77bcf86cd799439012",
      "fullName": "John Author",
      "bio": "Author biography..."
    }
  ],
  "categories": [
    {
      "id": "507f1f77bcf86cd799439013",
      "name": "Fiction",
      "slug": "fiction"
    }
  ],
  "publisher": "Publisher Name",
  "publicationDate": "2024-01-15",
  "language": "English",
  "pages": 350,
  "format": "hardcover",
  "price": 29.99,
  "originalPrice": 39.99,
  "discount": 25,
  "images": [
    {
      "id": "img1",
      "url": "https://example.com/image1.jpg",
      "alt": "Book cover front",
      "isPrimary": true
    },
    {
      "id": "img2",
      "url": "https://example.com/image2.jpg",
      "alt": "Book cover back",
      "isPrimary": false
    }
  ],
  "rating": {
    "average": 4.5,
    "count": 120
  },
  "stockStatus": "in_stock",
  "tags": ["bestseller", "award-winning"],
  "metadata": {
    "weight": 500,
    "dimensions": {
      "length": 23,
      "width": 15,
      "height": 3
    },
    "edition": "First Edition",
    "volume": 1
  },
  "createdAt": "2024-01-01T10:00:00Z",
  "updatedAt": "2024-12-26T15:30:00Z"
}
```

---

#### 3. Create Book

**Endpoint**: `POST /api/v1/books`

**Description**: Create a new book listing (seller/admin only).

**Authentication**: Required (API Key with SELLER or ADMIN role)

**Request Body**:
```json
{
  "isbn": "9780123456789",
  "title": "The Great Book",
  "subtitle": "A Comprehensive Guide",
  "description": "Book description...",
  "authorIds": ["507f1f77bcf86cd799439012"],
  "categoryIds": ["507f1f77bcf86cd799439013"],
  "publisher": "Publisher Name",
  "publicationDate": "2024-01-15",
  "language": "English",
  "pages": 350,
  "format": "hardcover",
  "price": 39.99,
  "originalPrice": 39.99,
  "tags": ["bestseller"],
  "searchKeywords": ["great", "book", "guide"],
  "metadata": {
    "weight": 500,
    "dimensions": {
      "length": 23,
      "width": 15,
      "height": 3
    },
    "edition": "First Edition"
  }
}
```

**Response** (201 Created):
```json
{
  "id": "507f1f77bcf86cd799439011",
  "isbn": "9780123456789",
  "title": "The Great Book",
  "status": "pending_approval",
  "message": "Book created successfully. Pending admin approval."
}
```

---

#### 4. Update Book

**Endpoint**: `PUT /api/v1/books/{bookId}`

**Description**: Update book information (seller can only update own books, admin can update any).

**Authentication**: Required (API Key with SELLER or ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**: (Same as create, all fields optional)

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439011",
  "message": "Book updated successfully"
}
```

---

#### 5. Delete Book

**Endpoint**: `DELETE /api/v1/books/{bookId}`

**Description**: Delete a book (seller can only delete own books, admin can delete any).

**Authentication**: Required (API Key with SELLER or ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Response** (200 OK):
```json
{
  "message": "Book deleted successfully"
}
```

---

#### 6. Get Book by ISBN

**Endpoint**: `GET /api/v1/books/isbn/{isbn}`

**Description**: Get book by ISBN.

**Authentication**: Not required

**Path Parameters**:
- `isbn` (string): ISBN-13 or ISBN-10

**Response** (200 OK): Same as Get Book Details

---

#### 7. Get Books by Category

**Endpoint**: `GET /api/v1/books/category/{categoryId}`

**Description**: Get books in a specific category.

**Authentication**: Not required

**Path Parameters**:
- `categoryId` (string): Category ID

**Query Parameters**: Same as List Books

**Response** (200 OK): Same as List Books

---

#### 8. Get Books by Author

**Endpoint**: `GET /api/v1/books/author/{authorId}`

**Description**: Get books by a specific author.

**Authentication**: Not required

**Path Parameters**:
- `authorId` (string): Author ID

**Query Parameters**: Same as List Books

**Response** (200 OK): Same as List Books

---

#### 9. Get Book Images

**Endpoint**: `GET /api/v1/books/{bookId}/images`

**Description**: Get all images for a book.

**Authentication**: Not required

**Path Parameters**:
- `bookId` (string): Book ID

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "images": [
    {
      "id": "img1",
      "url": "https://example.com/image1.jpg",
      "alt": "Book cover front",
      "isPrimary": true,
      "uploadedAt": "2024-01-01T10:00:00Z"
    }
  ]
}
```

---

#### 10. Upload Book Images

**Endpoint**: `POST /api/v1/books/{bookId}/images`

**Description**: Upload images for a book (seller/admin only).

**Authentication**: Required (API Key with SELLER or ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request**: Multipart form data
- `images` (file[]): Image files (max 5MB each, JPG/PNG)
- `alt` (string, optional): Alt text for images
- `isPrimary` (boolean, optional): Mark as primary image

**Response** (201 Created):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "uploadedImages": [
    {
      "id": "img1",
      "url": "https://example.com/image1.jpg",
      "alt": "Book cover",
      "isPrimary": true
    }
  ],
  "message": "Images uploaded successfully"
}
```

---

#### 11. Delete Book Image

**Endpoint**: `DELETE /api/v1/books/{bookId}/images/{imageId}`

**Description**: Delete a book image (seller/admin only).

**Authentication**: Required (API Key with SELLER or ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID
- `imageId` (string): Image ID

**Response** (200 OK):
```json
{
  "message": "Image deleted successfully"
}
```

### Authors Endpoints

#### 12. List Authors

**Endpoint**: `GET /api/v1/authors`

**Description**: Get paginated list of authors.

**Authentication**: Not required

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `search` (string, optional): Search by name
- `nationality` (string, optional): Filter by nationality

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "507f1f77bcf86cd799439012",
      "firstName": "John",
      "lastName": "Author",
      "fullName": "John Author",
      "bio": "Author biography...",
      "image": {
        "url": "https://example.com/author.jpg",
        "alt": "John Author"
      },
      "bookCount": 15
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 50,
  "totalPages": 3
}
```

---

#### 13. Get Author Details

**Endpoint**: `GET /api/v1/authors/{authorId}`

**Description**: Get detailed information about an author.

**Authentication**: Not required

**Path Parameters**:
- `authorId` (string): Author ID

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439012",
  "firstName": "John",
  "lastName": "Author",
  "fullName": "John Author",
  "bio": "Detailed biography...",
  "dateOfBirth": "1970-05-15",
  "nationality": "American",
  "image": {
    "url": "https://example.com/author.jpg",
    "alt": "John Author"
  },
  "website": "https://johnauthor.com",
  "socialMedia": {
    "twitter": "@johnauthor",
    "facebook": "johnauthor",
    "instagram": "johnauthor"
  },
  "bookCount": 15,
  "books": [
    {
      "id": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "isbn": "9780123456789"
    }
  ]
}
```

---

#### 14. Create Author

**Endpoint**: `POST /api/v1/authors`

**Description**: Create a new author (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "firstName": "John",
  "lastName": "Author",
  "bio": "Author biography...",
  "dateOfBirth": "1970-05-15",
  "nationality": "American",
  "website": "https://johnauthor.com",
  "socialMedia": {
    "twitter": "@johnauthor"
  }
}
```

**Response** (201 Created):
```json
{
  "id": "507f1f77bcf86cd799439012",
  "fullName": "John Author",
  "message": "Author created successfully"
}
```

---

#### 15. Update Author

**Endpoint**: `PUT /api/v1/authors/{authorId}`

**Description**: Update author information (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `authorId` (string): Author ID

**Request Body**: (Same as create, all fields optional)

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439012",
  "message": "Author updated successfully"
}
```

### Categories Endpoints

#### 16. List Categories

**Endpoint**: `GET /api/v1/categories`

**Description**: Get list of categories (hierarchical).

**Authentication**: Not required

**Query Parameters**:
- `parentId` (string, optional): Filter by parent category
- `isActive` (boolean, optional): Filter by active status

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "507f1f77bcf86cd799439013",
      "name": "Fiction",
      "slug": "fiction",
      "description": "Fiction books",
      "parentId": null,
      "image": {
        "url": "https://example.com/category.jpg",
        "alt": "Fiction"
      },
      "displayOrder": 1,
      "isActive": true,
      "bookCount": 500,
      "children": [
        {
          "id": "507f1f77bcf86cd799439014",
          "name": "Science Fiction",
          "slug": "science-fiction",
          "parentId": "507f1f77bcf86cd799439013",
          "bookCount": 150
        }
      ]
    }
  ]
}
```

---

#### 17. Get Category Details

**Endpoint**: `GET /api/v1/categories/{categoryId}`

**Description**: Get detailed information about a category.

**Authentication**: Not required

**Path Parameters**:
- `categoryId` (string): Category ID

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439013",
  "name": "Fiction",
  "slug": "fiction",
  "description": "Fiction books category",
  "parentId": null,
  "image": {
    "url": "https://example.com/category.jpg",
    "alt": "Fiction"
  },
  "displayOrder": 1,
  "isActive": true,
  "bookCount": 500
}
```

---

#### 18. Create Category

**Endpoint**: `POST /api/v1/categories`

**Description**: Create a new category (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "name": "Fiction",
  "description": "Fiction books category",
  "parentId": null,
  "displayOrder": 1,
  "isActive": true
}
```

**Response** (201 Created):
```json
{
  "id": "507f1f77bcf86cd799439013",
  "slug": "fiction",
  "message": "Category created successfully"
}
```

---

#### 19. Update Category

**Endpoint**: `PUT /api/v1/categories/{categoryId}`

**Description**: Update category information (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `categoryId` (string): Category ID

**Request Body**: (Same as create, all fields optional)

**Response** (200 OK):
```json
{
  "id": "507f1f77bcf86cd799439013",
  "message": "Category updated successfully"
}
```

---

#### 20. Delete Category

**Endpoint**: `DELETE /api/v1/categories/{categoryId}`

**Description**: Delete a category (admin only). Cannot delete if category has books or subcategories.

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `categoryId` (string): Category ID

**Response** (200 OK):
```json
{
  "message": "Category deleted successfully"
}
```

**Error Response** (409 Conflict):
```json
{
  "error": {
    "code": "CATEGORY_IN_USE",
    "message": "Cannot delete category with existing books or subcategories"
  }
}
```

## Search Integration

### Search-Ready Fields

The service maintains search-optimized fields:
- `searchKeywords`: Array of keywords for search
- Full-text indexes on title, description, and keywords
- Automatic keyword extraction from title and description

### Search Service Integration

When a book is created/updated:
1. Extract search keywords
2. Publish event to search service
3. Search service indexes the book

## Image Storage

### Image Requirements

- **Formats**: JPG, PNG, WebP
- **Max Size**: 5MB per image
- **Dimensions**: Recommended 800x1200px for book covers
- **Storage**: Cloud storage (AWS S3, Azure Blob, etc.)

### Image Processing

- Automatic thumbnail generation
- Image optimization
- CDN integration for fast delivery

## Integration Points

### With Inventory Service

- Book creation triggers inventory record creation
- Stock status updates affect book availability display

### With Search Service

- Book changes trigger search index updates
- Search keywords are maintained for indexing

### With Review Service

- Rating updates affect book rating display
- Review count updates book metadata

## Error Handling

### Common Error Codes

- `BOOK_NOT_FOUND`: Book with given ID not found
- `ISBN_ALREADY_EXISTS`: ISBN is already in use
- `INVALID_ISBN`: Invalid ISBN format
- `UNAUTHORIZED_BOOK_ACCESS`: User cannot modify this book
- `IMAGE_UPLOAD_FAILED`: Image upload failed
- `CATEGORY_IN_USE`: Category cannot be deleted

## Performance Optimization

### Caching

- Cache popular books (TTL: 1 hour)
- Cache category hierarchy (TTL: 24 hours)
- Cache author details (TTL: 1 hour)

### Database Optimization

- Compound indexes for common queries
- Text indexes for search
- Denormalized book counts for performance

