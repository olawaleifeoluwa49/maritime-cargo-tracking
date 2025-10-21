# Maritime Cargo Tracking System

A blockchain-based maritime cargo tracking system that monitors container shipments, port operations, and customs clearance for international shipping operations. This system provides transparent, immutable tracking of cargo movement across the global supply chain.

## 🌊 Overview

The Maritime Cargo Tracking System leverages blockchain technology to create a transparent and secure platform for tracking shipping containers as they move through ports, vessels, and customs facilities worldwide. This system addresses critical challenges in maritime logistics including cargo visibility, customs processing, and supply chain verification.

## 🚢 Real-World Application

Similar to how major shipping companies track containers globally, this system provides blockchain-based verification of cargo movement and customs processing. It ensures transparency and accountability in the complex world of international maritime shipping.

## 🏗️ System Architecture

### Core Components

1. **Container Tracker Contract** - Main smart contract for tracking container lifecycle
2. **Port Operations** - Manages port entry/exit events
3. **Customs Clearance** - Handles customs processing and documentation
4. **Vessel Management** - Tracks vessel assignments and movements

### Key Features

- **Real-time Container Tracking**: Monitor containers from origin to destination
- **Port Integration**: Seamless integration with port management systems
- **Customs Compliance**: Automated customs clearance processing
- **Supply Chain Visibility**: End-to-end visibility of cargo movement
- **Document Management**: Secure storage of shipping documentation
- **Stakeholder Notifications**: Real-time updates for all parties

## 📋 Smart Contract Functions

### Container Management
- `register-container`: Register new container for tracking
- `update-location`: Update container location and status
- `assign-vessel`: Assign container to shipping vessel
- `port-entry`: Record port entry events
- `port-exit`: Record port departure events

### Customs Operations
- `submit-customs-docs`: Submit required customs documentation
- `process-customs`: Process customs clearance
- `customs-approval`: Approve customs clearance
- `customs-hold`: Place container on customs hold

### Status Tracking
- `get-container-status`: Retrieve current container status
- `get-location-history`: Get complete location history
- `get-customs-status`: Check customs clearance status

## 🛠️ Technical Requirements

- **Clarity Smart Contracts**: Written in Clarity for Stacks blockchain
- **Container Standards**: Supports ISO container specifications
- **Port Protocols**: Compatible with standard port management systems
- **Customs Integration**: Supports international customs protocols

## 🚀 Getting Started

1. **Clone the Repository**
   ```bash
   git clone https://github.com/olawaleifeoluwa49/maritime-cargo-tracking.git
   cd maritime-cargo-tracking
   ```

2. **Install Dependencies**
   ```bash
   npm install
   ```

3. **Run Tests**
   ```bash
   clarinet test
   ```

4. **Deploy Contracts**
   ```bash
   clarinet deploy
   ```

## 📊 Data Structure

### Container Record
- Container ID (unique identifier)
- Current Location (port/vessel)
- Status (in-transit, at-port, customs-hold, delivered)
- Owner/Consignee information
- Cargo manifest
- Timestamps for all events

### Port Operations
- Port code (international standard)
- Entry/exit timestamps
- Handling operator
- Berth assignment
- Processing status

## 🔐 Security Features

- **Immutable Records**: All tracking data stored immutably on blockchain
- **Access Control**: Role-based access for different stakeholders
- **Data Integrity**: Cryptographic verification of all transactions
- **Audit Trail**: Complete audit trail for compliance purposes

## 🌍 Global Integration

- **Port Networks**: Integration with major global port networks
- **Shipping Lines**: Compatible with major shipping line systems
- **Customs Authorities**: Integration with international customs systems
- **Trade Partners**: Support for multi-party trade relationships

## 📈 Benefits

- **Reduced Transit Times**: Streamlined port operations and customs processing
- **Cost Reduction**: Elimination of manual tracking and documentation errors
- **Improved Security**: Enhanced cargo security through blockchain verification
- **Regulatory Compliance**: Automated compliance with international trade regulations
- **Real-time Visibility**: Complete supply chain visibility for all stakeholders

## 🤝 Stakeholders

- **Shipping Companies**: Primary users for container tracking
- **Port Authorities**: Port operations and terminal management
- **Customs Officials**: Customs clearance and compliance
- **Freight Forwarders**: Logistics coordination and management
- **Importers/Exporters**: Cargo owners and receivers
- **Insurance Companies**: Cargo insurance and risk assessment

## 📞 Support

For technical support and inquiries, please contact the development team or create an issue in the repository.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

*Built with ❤️ for the global maritime industry*