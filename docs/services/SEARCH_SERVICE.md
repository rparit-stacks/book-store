# Search Service Documentation

## Overview

The Search Service provides full-text search capabilities for books using Elasticsearch/OpenSearch. It supports advanced search with filters, faceted search, autocomplete suggestions, and trending searches. The service indexes book data from the Catalog Service and provides fast, relevant search results.

## Database Schema (Elasticsearch/OpenSearch)

### Books Index Mapping

```json
{
  "mappings": {
    "properties": {
      "bookId": {
        "type": "keyword"
      },
      "isbn": {
        "type": "keyword"
      },
      "title": {
        "type": "text",
        "analyzer": "standard",
        "fields": {
          "keyword": {
            "type": "keyword"
          },
          "suggest": {
            "type": "completion"
          }
        }
      },
      "subtitle": {
        "type": "text"
      },
      "description": {
        "type": "text",
        "analyzer": "standard"
      },
      "authors": {
        "type": "nested",
        "properties": {
          "id": {
            "type": "keyword"
          },
          "fullName": {
            "type": "text",
            "fields": {
              "keyword": {
                "type": "keyword"
              }
            }
          }
        }
      },
      "categories": {
        "type": "nested",
        "properties": {
          "id": {
            "type": "keyword"
          },
          "name": {
            "type": "keyword"
          },
          "slug": {
            "type": "keyword"
          }
        }
      },
      "publisher": {
        "type": "keyword"
      },
      "publicationDate": {
        "type": "date"
      },
      "language": {
        "type": "keyword"
      },
      "pages": {
        "type": "integer"
      },
      "format": {
        "type": "keyword"
      },
      "price": {
        "type": "float"
      },
      "originalPrice": {
        "type": "float"
      },
      "discount": {
        "type": "float"
      },
      "stockStatus": {
        "type": "keyword"
      },
      "rating": {
        "properties": {
          "average": {
            "type": "float"
          },
          "count": {
            "type": "integer"
          }
        }
      },
      "tags": {
        "type": "keyword"
      },
      "searchKeywords": {
        "type": "text",
        "analyzer": "standard"
      },
      "sellerId": {
        "type": "keyword"
      },
      "status": {
        "type": "keyword"
      },
      "images": {
        "type": "nested",
        "properties": {
          "url": {
            "type": "keyword"
          },
          "isPrimary": {
            "type": "boolean"
          }
        }
      },
      "createdAt": {
        "type": "date"
      },
      "updatedAt": {
        "type": "date"
      }
    }
  },
  "settings": {
    "analysis": {
      "analyzer": {
        "book_analyzer": {
          "type": "custom",
          "tokenizer": "standard",
          "filter": [
            "lowercase",
            "stop",
            "snowball"
          ]
        }
      }
    }
  }
}
```

### Search History Index (Optional)

```json
{
  "mappings": {
    "properties": {
      "userId": {
        "type": "keyword"
      },
      "query": {
        "type": "text"
      },
      "filters": {
        "type": "object"
      },
      "resultsCount": {
        "type": "integer"
      },
      "timestamp": {
        "type": "date"
      }
    }
  }
}
```

## API Endpoints

### 1. Search Books (Full-Text)

**Endpoint**: `GET /api/v1/search/books`

**Description**: Full-text search for books with pagination and basic filters.

**Authentication**: Not required

**Query Parameters**:
- `q` (string, required): Search query
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `sort` (string, optional): Sort field (relevance, price_asc, price_desc, rating, date)
- `minPrice` (decimal, optional): Minimum price filter
- `maxPrice` (decimal, optional): Maximum price filter
- `format` (string, optional): Filter by format
- `language` (string, optional): Filter by language
- `inStock` (boolean, optional): Filter by stock status

**Response** (200 OK):
```json
{
  "query": "fiction novel",
  "totalResults": 150,
  "page": 0,
  "size": 20,
  "results": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Fiction Novel",
      "subtitle": "A Tale of Adventure",
      "description": "An exciting fiction novel...",
      "authors": [
        {
          "id": "507f1f77bcf86cd799439012",
          "fullName": "John Author"
        }
      ],
      "categories": [
        {
          "id": "507f1f77bcf86cd799439013",
          "name": "Fiction",
          "slug": "fiction"
        }
      ],
      "price": 29.99,
      "originalPrice": 39.99,
      "discount": 25,
      "rating": {
        "average": 4.5,
        "count": 120
      },
      "stockStatus": "in_stock",
      "image": "https://example.com/book.jpg",
      "relevanceScore": 0.95
    }
  ],
  "facets": {
    "categories": [
      {
        "id": "507f1f77bcf86cd799439013",
        "name": "Fiction",
        "count": 75
      },
      {
        "id": "507f1f77bcf86cd799439014",
        "name": "Mystery",
        "count": 30
      }
    ],
    "authors": [
      {
        "id": "507f1f77bcf86cd799439012",
        "fullName": "John Author",
        "count": 15
      }
    ],
    "priceRanges": [
      {
        "range": "0-25",
        "count": 50
      },
      {
        "range": "25-50",
        "count": 75
      },
      {
        "range": "50+",
        "count": 25
      }
    ],
    "formats": [
      {
        "format": "hardcover",
        "count": 60
      },
      {
        "format": "paperback",
        "count": 90
      }
    ]
  }
}
```

---

### 2. Advanced Search with Filters

**Endpoint**: `GET /api/v1/search/books/advanced`

**Description**: Advanced search with multiple filters and complex queries.

**Authentication**: Not required

**Query Parameters**:
- `q` (string, optional): Search query
- `page` (int, default: 0)
- `size` (int, default: 20)
- `authors` (string, optional): Comma-separated author IDs
- `categories` (string, optional): Comma-separated category IDs
- `publisher` (string, optional): Publisher name
- `minPrice` (decimal, optional)
- `maxPrice` (decimal, optional)
- `minRating` (decimal, optional): Minimum rating (0-5)
- `format` (string, optional): Comma-separated formats
- `language` (string, optional)
- `publicationDateFrom` (date, optional)
- `publicationDateTo` (date, optional)
- `inStock` (boolean, optional)
- `sort` (string, optional): Sort field and order (e.g., "price_asc", "rating_desc")

**Request Body** (Alternative - POST for complex queries):
```json
{
  "query": {
    "bool": {
      "must": [
        {
          "multi_match": {
            "query": "fiction novel",
            "fields": ["title^3", "description", "searchKeywords"]
          }
        }
      ],
      "filter": [
        {
          "range": {
            "price": {
              "gte": 10,
              "lte": 50
            }
          }
        },
        {
          "term": {
            "stockStatus": "in_stock"
          }
        }
      ]
    }
  },
  "sort": [
    {
      "rating.average": {
        "order": "desc"
      }
    }
  ],
  "from": 0,
  "size": 20
}
```

**Response** (200 OK): Same format as Search Books

---

### 3. Get Search Suggestions (Autocomplete)

**Endpoint**: `GET /api/v1/search/suggestions`

**Description**: Get search suggestions/autocomplete based on partial query.

**Authentication**: Not required

**Query Parameters**:
- `q` (string, required): Partial search query (minimum 2 characters)
- `limit` (int, default: 10): Maximum number of suggestions

**Response** (200 OK):
```json
{
  "query": "fic",
  "suggestions": [
    {
      "text": "fiction",
      "type": "category",
      "count": 500
    },
    {
      "text": "fiction novels",
      "type": "query",
      "count": 200
    },
    {
      "text": "The Fiction Book",
      "type": "book",
      "bookId": "507f1f77bcf86cd799439011"
    }
  ]
}
```

**Suggestion Types**:
- `query`: Popular search queries
- `book`: Book titles
- `author`: Author names
- `category`: Category names

---

### 4. Index Book (Internal)

**Endpoint**: `POST /api/v1/search/index/book`

**Description**: Index a book in the search engine (internal use).

**Authentication**: Required (API Key - Internal services)

**Request Body**:
```json
{
  "bookId": "507f1f77bcf86cd799439011",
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
  "stockStatus": "in_stock",
  "rating": {
    "average": 4.5,
    "count": 120
  },
  "tags": ["bestseller"],
  "searchKeywords": ["great", "book", "guide"],
  "sellerId": "507f1f77bcf86cd799439014",
  "status": "approved",
  "images": [
    {
      "url": "https://example.com/book.jpg",
      "isPrimary": true
    }
  ],
  "createdAt": "2024-01-01T10:00:00Z",
  "updatedAt": "2025-12-26T15:30:00Z"
}
```

**Response** (201 Created):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "indexed": true,
  "message": "Book indexed successfully"
}
```

---

### 5. Update Book Index

**Endpoint**: `PUT /api/v1/search/index/book/{bookId}`

**Description**: Update an existing book in the search index (internal use).

**Authentication**: Required (API Key - Internal services)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**: Same as Index Book

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "updated": true,
  "message": "Book index updated successfully"
}
```

---

### 6. Remove Book from Index

**Endpoint**: `DELETE /api/v1/search/index/book/{bookId}`

**Description**: Remove a book from the search index (internal use).

**Authentication**: Required (API Key - Internal services)

**Path Parameters**:
- `bookId` (string): Book ID

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "deleted": true,
  "message": "Book removed from index successfully"
}
```

---

### 7. Bulk Index Books (Internal)

**Endpoint**: `POST /api/v1/search/index/bulk`

**Description**: Index multiple books at once (internal use).

**Authentication**: Required (API Key - Internal services)

**Request Body**:
```json
{
  "books": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "Book 1",
      ...
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "title": "Book 2",
      ...
    }
  ]
}
```

**Response** (200 OK):
```json
{
  "indexed": 2,
  "failed": 0,
  "results": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "status": "success"
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "status": "success"
    }
  ]
}
```

---

### 8. Get Trending Searches

**Endpoint**: `GET /api/v1/search/trending`

**Description**: Get trending search queries.

**Authentication**: Not required

**Query Parameters**:
- `limit` (int, default: 10): Number of trending searches
- `period` (string, optional): Time period ("day", "week", "month", default: "day")

**Response** (200 OK):
```json
{
  "period": "day",
  "trending": [
    {
      "query": "fiction novels",
      "count": 500,
      "trend": "up",
      "change": 25
    },
    {
      "query": "mystery books",
      "count": 300,
      "trend": "up",
      "change": 15
    },
    {
      "query": "science fiction",
      "count": 250,
      "trend": "down",
      "change": -10
    }
  ]
}
```

## Search Algorithms

### Relevance Scoring

The search uses Elasticsearch's default relevance scoring with custom boosting:

1. **Title Match**: Boosted 3x (title^3)
2. **Description Match**: Standard weight
3. **Keyword Match**: Standard weight
4. **Author Match**: Boosted 2x
5. **Category Match**: Boosted 1.5x

### Query Types

**Simple Query**:
- Searches across title, description, and keywords
- Uses standard analyzer
- Supports phrase matching

**Multi-Match Query**:
- Searches multiple fields with different weights
- Supports best_fields, most_fields, cross_fields strategies

**Bool Query**:
- Combines must, should, must_not, and filter clauses
- Supports complex filtering

## Indexing Strategy

### Initial Indexing

1. Catalog Service publishes book creation/update events
2. Search Service consumes events
3. Books are indexed in Elasticsearch
4. Index status is tracked

### Update Strategy

- **Real-time**: Index immediately on book update
- **Bulk**: Batch updates for efficiency
- **Scheduled**: Full reindexing nightly

### Index Maintenance

- **Refresh Interval**: 1 second (for near real-time search)
- **Replication**: 1 replica for high availability
- **Sharding**: 5 shards for distribution

## Integration Points

### With Catalog Service

- **Book Creation**: Index new books
- **Book Updates**: Update index on changes
- **Book Deletion**: Remove from index
- **Bulk Sync**: Periodic full sync

### With Inventory Service

- **Stock Updates**: Update stock status in index
- **Availability**: Filter by stock status

### With Review Service

- **Rating Updates**: Update rating in index
- **Review Count**: Update review count

## Performance Optimization

### Caching

- Cache popular search queries (TTL: 5 minutes)
- Cache trending searches (TTL: 1 hour)
- Cache autocomplete suggestions (TTL: 10 minutes)

### Query Optimization

- Use filters instead of queries when possible (faster)
- Limit result size for pagination
- Use scroll API for large result sets
- Optimize aggregations

### Index Optimization

- Regular index optimization
- Remove old/unused indices
- Monitor index size and performance

## Error Handling

### Common Error Codes

- `SEARCH_ERROR`: General search error
- `INVALID_QUERY`: Invalid search query
- `INDEX_ERROR`: Error indexing document
- `BOOK_NOT_FOUND_IN_INDEX`: Book not found in search index

## Monitoring

### Metrics

- Search query count
- Average response time
- Search success rate
- Index size
- Query performance
- Popular queries

### Alerts

- High search error rate
- Slow query performance
- Index failures
- Index size warnings

