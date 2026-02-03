A decentralized platform empowering small weavers to tokenize their textile products, verify quality, trade goods, and participate in cooperative governance on the Stacks blockchain.

## 🌟 Overview

LoomDAO creates a transparent marketplace where traditional weavers can:
- Register their textile products with detailed specifications
- Get products quality-verified by authorized experts
- Trade through secure escrow transactions
- Build reputation through customer reviews
- Participate in cooperative governance

## ✨ Key Features

### 👥 Weaver Registration & Profiles
- Comprehensive weaver profiles with location and specialization
- Reputation scoring system based on sales and reviews
- Verification status for trusted artisans

### 📦 Product Management
- Detailed product registration with:
  - Category (Cotton, Silk, Wool, Linen, Mixed)
  - Thread count and dimensions
  - Pattern descriptions
  - Pricing and quantity management

### 🔍 Quality Verification System
- Authorized quality verifiers
- Three-tier quality grading (Basic, Standard, Premium)
- Verification fees for sustainable operations
- Expert reputation tracking

### 🛒 Secure Marketplace
- Escrow-based order system
- Multi-stage order processing (Pending → Confirmed → Shipped → Delivered)
- Platform fee collection for DAO treasury
- Automated payment distribution

### ⭐ Reputation & Reviews
- 5-star rating system
- Review comments for detailed feedback
- Dynamic reputation calculation
- Transparent quality tracking

## 🏗️ Smart Contract Architecture

### Constants
```clarity
;; Product Categories
CATEGORY_COTTON = 1
CATEGORY_SILK = 2
CATEGORY_WOOL = 3
CATEGORY_LINEN = 4
CATEGORY_MIXED = 5

;; Quality Grades
QUALITY_BASIC = 1
QUALITY_STANDARD = 2
QUALITY_PREMIUM = 3
```

### Core Data Structures

#### Weavers Map
```clarity
{
    name: string-ascii 50,
    location: string-ascii 100,
    speciality: uint,
    reputation-score: uint,
    total-sales: uint,
    joined-at: uint,
    verified: bool
}
```

#### Products Map
```clarity
{
    weaver: principal,
    name: string-ascii 100,
    description: string-ascii 500,
    category: uint,
    quality-grade: uint,
    price-per-unit: uint,
    available-quantity: uint,
    total-quantity: uint,
    thread-count: uint,
    dimensions: string-ascii 50,
    pattern: string-ascii 100,
    created-at: uint,
    verified: bool,
    verifier: optional principal
}
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- [Node.js](https://nodejs.org/) for testing
- Stacks wallet for deployment

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd LoomDAO

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Contract Deployment
```bash
# Deploy to testnet
clarinet publish --testnet

# Deploy to mainnet (when ready)
clarinet publish --mainnet
```

## 📋 Usage Guide

### For Weavers

1. **Register as a Weaver**
```clarity
(register-weaver "Maya Textile Arts" "Gujarat, India" u1) ;; Cotton speciality
```

2. **Register a Product**
```clarity
(register-product 
    "Handwoven Cotton Saree" 
    "Traditional handwoven cotton saree with intricate border patterns"
    u1 ;; Cotton category
    u5000 ;; Price per unit in microSTX
    u10 ;; Quantity available
    u80 ;; Thread count
    "6m x 1.2m" ;; Dimensions
    "Traditional Gujarati motifs"
)
```

3. **Confirm Orders**
```clarity
(confirm-order u1) ;; Confirm order ID 1
```

### For Buyers

1. **Browse Products**
```clarity
(get-product u1) ;; Get details of product ID 1
```

2. **Create Order**
```clarity
(create-order u1 u2) ;; Order 2 units of product ID 1
```

3. **Complete Order & Pay**
```clarity
(complete-order u1) ;; Complete order ID 1
```

4. **Submit Review**
```clarity
(submit-review u1 u5 "Excellent quality and fast delivery!")
```

### For Quality Verifiers

1. **Register as Verifier** (Contract owner only)
```clarity
(register-quality-verifier 
    'SP123...VERIFIER
    "Textile Quality Expert"
    "20 years experience in cotton textile quality assessment"
)
```

2. **Verify Product Quality**
```clarity
(verify-product-quality u1 u3) ;; Assign premium quality to product ID 1
```

## 💰 Economics

### Platform Fees
- **Quality Verification**: 100 microSTX per verification
- **Platform Fee**: 2.5% of transaction value
- **DAO Treasury**: Accumulated from platform fees for governance

### Revenue Distribution
- 97.5% to weaver after successful delivery
- 2.5% to DAO treasury for platform maintenance and development

## 🔒 Security Features

- **Escrow System**: Payments held in contract until delivery confirmation
- **Multi-stage Validation**: Orders require confirmation from both parties
- **Access Control**: Role-based permissions for different functions
- **Error Handling**: Comprehensive error codes and validations

## 🌐 API Reference

### Public Functions

#### Weaver Management
- `register-weaver(name, location, speciality)` - Register new weaver
- `get-weaver(weaver-principal)` - Get weaver profile

#### Product Management
- `register-product(...)` - Register new textile product
- `get-product(product-id)` - Get product details

#### Order Processing
- `create-order(product-id, quantity)` - Create new order
- `confirm-order(order-id)` - Confirm order (weaver)
- `complete-order(order-id)` - Complete order (buyer)
- `get-order(order-id)` - Get order details

#### Quality Verification
- `register-quality-verifier(verifier, name, expertise)` - Register verifier
- `verify-product-quality(product-id, quality-grade)` - Verify product

#### Reviews & Reputation
- `submit-review(order-id, rating, comment)` - Submit product review

### Read-Only Functions
- `get-platform-stats()` - Get platform statistics
- `get-product-counter()` - Get total products count
- `get-order-counter()` - Get total orders count

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive tests for new features
- Update documentation for API changes
- Ensure `clarinet check` passes

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with ❤️ for traditional weavers worldwide
- Powered by [Stacks](https://stacks.co) blockchain
- Developed with [Clarinet](https://docs.hiro.so/clarinet)

## 📞 Support

For support and questions:
- Create an issue on GitHub
- Join our community discussions
- Documentation: [docs/](docs/)

---

**LoomDAO** - Weaving the future of decentralized textile commerce 🧵✨