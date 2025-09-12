
# Simple Bank System Documentation

## Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Smart Contract Reference](#smart-contract-reference)
- [Algorithm Analysis](#algorithm-analysis)
- [Deployment Guide](#deployment-guide)
- [Usage Examples](#usage-examples)
- [Security Considerations](#security-considerations)
- [Gas Optimization](#gas-optimization)
- [Testing Strategy](#testing-strategy)
- [Troubleshooting](#troubleshooting)

## Overview

The Simple Bank System is a blockchain-based banking application implemented as an Ethereum smart contract. It provides core banking functionalities including account creation, deposits, withdrawals, transfers, and transaction history tracking.

### Key Features
- **Account Management**: Create and manage user accounts
- **Deposit Operations**: Add funds to accounts using ETH
- **Withdrawal Operations**: Secure fund withdrawal with balance validation
- **Transfer System**: Inter-account fund transfers
- **Transaction History**: Complete audit trail of all operations
- **Event Logging**: Blockchain events for transparency
- **Access Control**: Owner privileges and user permissions

### Technology Stack
- **Solidity**: ^0.8.0
- **OpenZeppelin**: Security patterns and utilities
- **Ethereum Virtual Machine (EVM)**: Runtime environment
- **Web3**: Frontend integration capabilities

## Architecture

### Data Structures

#### Account Struct
```solidity
struct Account {
    string name;           // Account holder's name
    uint256 balance;       // Current balance in wei
    bool exists;          // Account existence flag
    uint256 transactionCount; // Total transaction count
}
```

#### Transaction Struct
```solidity
struct Transaction {
    address account;       // Transaction initiator
    string transactionType; // Operation type
    uint256 amount;        // Transaction amount
    uint256 timestamp;     // Block timestamp
    address counterparty;  // Transfer recipient (if applicable)
}
```

### Storage Mappings

| Mapping | Purpose | Gas Cost |
|---------|---------|----------|
| `accounts` | User account data | O(1) lookup |
| `transactionHistory` | Transaction records | O(1) access |
| `accountList` | Address enumeration | O(n) iteration |

### Access Control Modifiers

#### onlyAccountHolder
```solidity
modifier onlyAccountHolder() {
    require(accounts[msg.sender].exists, "Account does not exist");
    _;
}
```
**Purpose**: Restricts access to account holders only
**Gas Cost**: ~300 gas per check

#### validAmount
```solidity
modifier validAmount(uint256 _amount) {
    require(_amount > 0, "Amount must be greater than zero");
    _;
}
```
**Purpose**: Validates transaction amounts
**Gas Cost**: ~200 gas per check

#### onlyOwner
```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "Only owner can call this function");
    _;
}
```
**Purpose**: Restricts admin functions to contract owner
**Gas Cost**: ~300 gas per check

## Smart Contract Reference

### Constructor
```solidity
constructor() {
    owner = msg.sender;
}
```
**Description**: Initializes contract with deployer as owner
**Gas Cost**: ~21,000 gas

### Public Functions

#### createAccount(string memory _name)
**Purpose**: Creates a new bank account
**Parameters**:
- `_name`: Account holder's name (non-empty string)

**Requirements**:
- Account must not already exist
- Name cannot be empty

**Events**: `AccountCreated(address indexed account, string name)`
**Gas Cost**: ~50,000-70,000 gas

#### deposit()
**Purpose**: Deposits ETH into caller's account
**Modifiers**: `onlyAccountHolder`, `validAmount`
**Payable**: Yes (requires ETH transfer)

**Requirements**:
- Account must exist
- ETH value must be > 0

**Events**: `Deposit(address indexed account, uint256 amount, uint256 newBalance)`
**Gas Cost**: ~30,000-45,000 gas

#### withdraw(uint256 _amount)
**Purpose**: Withdraws ETH from caller's account
**Parameters**:
- `_amount`: Amount to withdraw in wei

**Requirements**:
- Account must exist
- Amount must be > 0
- Sufficient balance required

**Events**: `Withdrawal(address indexed account, uint256 amount, uint256 newBalance)`
**Gas Cost**: ~35,000-50,000 gas

#### transfer(address _to, uint256 _amount)
**Purpose**: Transfers funds between accounts
**Parameters**:
- `_to`: Recipient's address
- `_amount`: Transfer amount in wei

**Requirements**:
- Both accounts must exist
- Sufficient balance required
- Cannot transfer to self

**Events**: `Transfer(address indexed from, address indexed to, uint256 amount)`
**Gas Cost**: ~60,000-80,000 gas

### View Functions

#### getBalance()
**Returns**: Current account balance in wei
**Gas Cost**: ~1,000 gas

#### getAccountInfo()
**Returns**: Account name, balance, and transaction count
**Gas Cost**: ~2,000 gas

#### getTransactionHistory()
**Returns**: Array of all transactions for caller's account
**Gas Cost**: ~5,000 + (1,000 × number of transactions)

#### accountExists(address _account)
**Returns**: Boolean indicating if account exists
**Gas Cost**: ~500 gas

## Algorithm Analysis

### Time Complexity

| Operation | Average Case | Worst Case |
|-----------|-------------|------------|
| Account Creation | O(1) | O(1) |
| Deposit | O(1) | O(1) |
| Withdrawal | O(1) | O(1) |
| Transfer | O(1) | O(1) |
| Balance Lookup | O(1) | O(1) |
| Transaction History | O(n) | O(n) |

### Space Complexity

| Data Structure | Space | Growth Rate |
|----------------|-------|-------------|
| Account Storage | O(n) | Linear with users |
| Transaction History | O(m) | Linear with transactions |
| Account List | O(n) | Linear with users |

Where:
- n = number of accounts
- m = total number of transactions

### Security Algorithms

#### Balance Validation
```solidity
require(accounts[msg.sender].balance >= _amount, "Insufficient funds");
```
**Purpose**: Prevents overdrafts and negative balances
**Algorithm**: Simple comparison check before state modification

#### Reentrancy Protection
The contract follows the "Checks-Effects-Interactions" pattern:
1. **Checks**: Validate conditions
2. **Effects**: Update state variables
3. **Interactions**: External calls (transfer ETH)

#### Integer Overflow Protection
Using Solidity ^0.8.0 provides automatic overflow protection without additional libraries.

## Deployment Guide

### Prerequisites
- Node.js >= 14.0.0
- Ethereum wallet (MetaMask)
- ETH for gas fees
- Development framework (Hardhat/Truffle/Remix)

### Using Remix IDE
1. Go to [remix.ethereum.org](https://remix.ethereum.org)
2. Create new file: `SimpleBank.sol`
3. Paste the contract code
4. Select compiler version: 0.8.0+
5. Compile contract
6. Deploy to desired network

### Using Hardhat
```bash
npm install --save-dev hardhat
npx hardhat init
```

Create deployment script:
```javascript
async function main() {
    const SimpleBank = await ethers.getContractFactory("SimpleBank");
    const simpleBank = await SimpleBank.deploy();
    await simpleBank.deployed();
    console.log("SimpleBank deployed to:", simpleBank.address);
}
```

Deploy:
```bash
npx hardhat run scripts/deploy.js --network mainnet
```

### Network Configuration

#### Ethereum Mainnet
- **Gas Price**: 20-100 gwei
- **Deployment Cost**: ~1,200,000 gas (~$50-250)
- **Transaction Cost**: 30,000-80,000 gas

#### Polygon (MATIC)
- **Gas Price**: 30-100 gwei
- **Deployment Cost**: ~1,200,000 gas (~$1-5)
- **Transaction Cost**: 30,000-80,000 gas

#### Binance Smart Chain
- **Gas Price**: 5-10 gwei
- **Deployment Cost**: ~1,200,000 gas (~$2-10)
- **Transaction Cost**: 30,000-80,000 gas

## Usage Examples

### Web3.js Integration
```javascript
const Web3 = require('web3');
const web3 = new Web3('https://mainnet.infura.io/v3/YOUR_PROJECT_ID');

const contract = new web3.eth.Contract(ABI, CONTRACT_ADDRESS);

// Create account
await contract.methods.createAccount("John Doe").send({
    from: userAddress,
    gas: 100000
});

// Deposit 1 ETH
await contract.methods.deposit().send({
    from: userAddress,
    value: web3.utils.toWei('1', 'ether'),
    gas: 50000
});

// Transfer 0.5 ETH
await contract.methods.transfer(recipientAddress, web3.utils.toWei('0.5', 'ether')).send({
    from: userAddress,
    gas: 80000
});
```

### Ethers.js Integration
```javascript
const { ethers } = require('ethers');

const provider = new ethers.providers.JsonRpcProvider('YOUR_RPC_URL');
const signer = new ethers.Wallet('YOUR_PRIVATE_KEY', provider);
const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, signer);

// Check balance
const balance = await contract.getBalance();
console.log(`Balance: ${ethers.utils.formatEther(balance)} ETH`);

// Withdraw 0.1 ETH
await contract.withdraw(ethers.utils.parseEther('0.1'));
```

## Security Considerations

### Access Control
- **Account Isolation**: Users can only access their own accounts
- **Owner Privileges**: Admin functions restricted to contract owner
- **Existence Validation**: All operations check account existence

### Financial Security
- **Balance Validation**: Prevents overdrafts and negative balances
- **Amount Validation**: Ensures positive transaction amounts
- **Reentrancy Protection**: Follows secure interaction patterns

### Input Validation
```solidity
require(bytes(_name).length > 0, "Name cannot be empty");
require(_amount > 0, "Amount must be greater than zero");
require(_to != msg.sender, "Cannot transfer to yourself");
```

### Emergency Procedures
```solidity
function emergencyWithdraw(uint256 _amount) public onlyOwner {
    require(_amount <= address(this).balance, "Insufficient contract balance");
    payable(owner).transfer(_amount);
}
```

## Gas Optimization

### Storage Optimization
- **Packed Structs**: Group variables efficiently
- **Mapping over Arrays**: O(1) lookups vs O(n) searches
- **Event Logging**: Use events instead of storage for historical data

### Function Optimization
```solidity
// Optimized: Single storage read
Account memory account = accounts[msg.sender];
account.balance += msg.value;
accounts[msg.sender] = account;

// Expensive: Multiple storage reads
accounts[msg.sender].balance += msg.value;
accounts[msg.sender].transactionCount++;
```

### Gas Cost Table

| Operation | Estimated Gas | USD Cost (50 gwei) |
|-----------|---------------|-------------------|
| Deploy Contract | 1,200,000 | $60-120 |
| Create Account | 65,000 | $3-6 |
| Deposit | 40,000 | $2-4 |
| Withdraw | 45,000 | $2-5 |
| Transfer | 75,000 | $4-8 |
| View Balance | 1,000 | $0.05 |

## Testing Strategy

### Unit Tests
```solidity
contract SimpleBankTest {
    SimpleBank bank;
    
    function setUp() public {
        bank = new SimpleBank();
    }
    
    function testCreateAccount() public {
        bank.createAccount("Test User");
        assertTrue(bank.accountExists(address(this)));
    }
    
    function testDeposit() public {
        bank.createAccount("Test User");
        bank.deposit{value: 1 ether}();
        assertEq(bank.getBalance(), 1 ether);
    }
}
```

### Integration Tests
- **Multi-user scenarios**: Test interactions between different accounts
- **Edge cases**: Test boundary conditions and error states
- **Gas usage**: Monitor gas consumption for optimization

### Security Testing
- **Reentrancy attacks**: Test with malicious contracts
- **Integer overflow**: Test with maximum values
- **Access control**: Verify unauthorized access prevention

## Troubleshooting

### Common Errors

#### "Account does not exist"
**Cause**: Trying to perform operations without creating account first
**Solution**: Call `createAccount()` before other operations

#### "Insufficient funds"
**Cause**: Attempting to withdraw/transfer more than available balance
**Solution**: Check balance with `getBalance()` before transactions

#### "Gas limit exceeded"
**Cause**: Transaction requires more gas than provided
**Solution**: Increase gas limit or optimize contract calls

#### "Revert: Amount must be greater than zero"
**Cause**: Sending zero or negative amounts
**Solution**: Validate input amounts before calling contract functions

### Debug Tips
1. **Use Events**: Monitor contract events for transaction tracking
2. **Gas Estimation**: Use `estimateGas()` before sending transactions
3. **Network Status**: Check network congestion and gas prices
4. **Balance Verification**: Always verify balances before operations

### Performance Optimization
- **Batch Operations**: Group multiple transactions when possible
- **Off-chain Calculations**: Perform complex computations off-chain
- **State Minimization**: Store only essential data on-chain

## Conclusion

The Simple Bank system provides a robust foundation for blockchain-based banking applications. Its modular design, comprehensive security measures, and efficient algorithms make it suitable for both educational purposes and production deployment with appropriate scaling considerations.

##contract

<img width="1920" height="1080" alt="Screenshot (1)" src="https://github.com/user-attachments/assets/e85283d0-43b2-49e8-9f4a-9f7fd1473ae2" />

For support or contributions, please refer to the project repository or contact the development team.
