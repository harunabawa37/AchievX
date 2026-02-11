
## 🎯 Overview

The AchievX smart contract enables educational institutions to mint achievement NFTs for students, creating a permanent, verifiable record of academic and personal accomplishments. These digital certificates can be collected, displayed, and potentially traded, gamifying the learning experience.

## ✨ Features

- **Achievement Minting**: Institutions can mint unique NFTs representing various student achievements
- **Achievement Categories**: Support for different types of achievements (academic, sports, arts, leadership, etc.)
- **Metadata Storage**: Rich metadata including achievement details, date earned, and issuing institution
- **Transfer System**: Students can transfer their achievement NFTs to others
- **Achievement Verification**: Public verification of achievement authenticity
- **Institution Management**: Authorized institutions can mint achievements
- **Achievement Levels**: Support for different achievement levels (bronze, silver, gold, platinum)

## 🏗️ Architecture

The system consists of a single smart contract that manages:
- NFT minting and ownership
- Achievement metadata
- Institution authorization
- Transfer mechanisms
- Achievement verification

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd AchievX
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## 📋 Usage

### For Educational Institutions

1. **Get Authorized**: Institutions must be added as authorized minters by the contract owner
2. **Mint Achievements**: Create NFTs for student accomplishments
3. **Set Metadata**: Include detailed information about the achievement

### For Students

1. **Receive NFTs**: Students automatically own achievement NFTs minted for them
2. **View Collection**: Check owned achievements and their details
3. **Transfer NFTs**: Share or trade achievement NFTs with others

## 🎨 Achievement Categories

- **Academic Excellence**: High grades, perfect attendance, academic competitions
- **Sports & Athletics**: Tournament wins, team participation, fitness milestones
- **Arts & Creativity**: Art competitions, musical performances, creative projects
- **Leadership**: Student government, club leadership, community service
- **STEM**: Science fairs, coding competitions, innovation projects
- **Community Service**: Volunteer hours, charity work, social impact

## 🔧 Smart Contract Functions

### Public Functions
- `mint-achievement`: Mint new achievement NFT
- `transfer`: Transfer NFT ownership
- `get-owner`: Get NFT owner
- `get-achievement-details`: Get achievement metadata
- `add-authorized-institution`: Add institution as authorized minter
- `set-achievement-uri`: Update achievement metadata URI

### Read-Only Functions
- `get-last-token-id`: Get the latest token ID
- `get-token-uri`: Get token metadata URI
- `is-authorized-institution`: Check if institution is authorized
- `get-achievement-by-category`: Filter achievements by category

## 📊 Data Structures

### Achievement Metadata
```clarity
{
  achievement-type: (string-ascii 50),
  category: (string-ascii 30),
  level: (string-ascii 20),
  description: (string-ascii 500),
  date-earned: uint,
  institution: principal,
  student: principal,
  metadata-uri: (string-ascii 200)
}
```

## 🧪 Testing

Run the test suite to ensure contract functionality:

```bash
clarinet test
```

Tests cover:
- NFT minting and ownership
- Achievement metadata storage
- Transfer functionality
- Authorization mechanisms
- Error handling

## 📈 Future Enhancements

- Achievement verification system
- Skill-based achievement recommendations
- Integration with learning management systems
- Achievement marketplace
- Gamification features (achievement chains, rewards)
- Cross-institutional achievement recognition

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♀️ Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Check the documentation

## 🎓 Educational Impact

AchievX aims to:
- Motivate students through gamified achievements
- Create permanent records of student accomplishments
- Enable new forms of credential verification
- Foster healthy competition and collaboration
- Support diverse learning paths and achievements

---

Built with ❤️ for the future of education on Stacks blockchain.