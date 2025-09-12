// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Simple Bank Smart Contract
 * @dev A basic banking system implemented on the blockchain
 */
contract SimpleBank {
    
    // Events for logging transactions
    event AccountCreated(address indexed account, string name);
    event Deposit(address indexed account, uint256 amount, uint256 newBalance);
    event Withdrawal(address indexed account, uint256 amount, uint256 newBalance);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    
    // Account structure
    struct Account {
        string name;
        uint256 balance;
        bool exists;
        uint256 transactionCount;
    }
    
    // Transaction structure
    struct Transaction {
        address account;
        string transactionType;
        uint256 amount;
        uint256 timestamp;
        address counterparty;
    }
    
    // State variables
    mapping(address => Account) private accounts;
    mapping(address => Transaction[]) private transactionHistory;
    address[] private accountList;
    address public owner;
    uint256 public totalDeposits;
    
    // Modifiers
    modifier onlyAccountHolder() {
        require(accounts[msg.sender].exists, "Account does not exist");
        _;
    }
    
    modifier validAmount(uint256 _amount) {
        require(_amount > 0, "Amount must be greater than zero");
        _;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    // Constructor
    constructor() {
        owner = msg.sender;
    }
    
    /**
     * @dev Create a new bank account
     */
    function createAccount(string memory _name) public {
        require(!accounts[msg.sender].exists, "Account already exists");
        require(bytes(_name).length > 0, "Name cannot be empty");
        
        accounts[msg.sender] = Account({
            name: _name,
            balance: 0,
            exists: true,
            transactionCount: 0
        });
        
        accountList.push(msg.sender);
        emit AccountCreated(msg.sender, _name);
    }
    
    /**
     * @dev Deposit funds into account
     */
    function deposit() public payable onlyAccountHolder validAmount(msg.value) {
        accounts[msg.sender].balance += msg.value;
        accounts[msg.sender].transactionCount++;
        totalDeposits += msg.value;
        
        transactionHistory[msg.sender].push(Transaction({
            account: msg.sender,
            transactionType: "deposit",
            amount: msg.value,
            timestamp: block.timestamp,
            counterparty: address(0)
        }));
        
        emit Deposit(msg.sender, msg.value, accounts[msg.sender].balance);
    }
    
    /**
     * @dev Withdraw funds from account
     */
    function withdraw(uint256 _amount) public onlyAccountHolder validAmount(_amount) {
        require(accounts[msg.sender].balance >= _amount, "Insufficient funds");
        
        accounts[msg.sender].balance -= _amount;
        accounts[msg.sender].transactionCount++;
        totalDeposits -= _amount;
        
        transactionHistory[msg.sender].push(Transaction({
            account: msg.sender,
            transactionType: "withdrawal",
            amount: _amount,
            timestamp: block.timestamp,
            counterparty: address(0)
        }));
        
        payable(msg.sender).transfer(_amount);
        emit Withdrawal(msg.sender, _amount, accounts[msg.sender].balance);
    }
    
    /**
     * @dev Transfer funds to another account
     */
    function transfer(address _to, uint256 _amount) public onlyAccountHolder validAmount(_amount) {
        require(accounts[_to].exists, "Recipient account does not exist");
        require(accounts[msg.sender].balance >= _amount, "Insufficient funds");
        require(_to != msg.sender, "Cannot transfer to yourself");
        
        accounts[msg.sender].balance -= _amount;
        accounts[_to].balance += _amount;
        
        accounts[msg.sender].transactionCount++;
        accounts[_to].transactionCount++;
        
        transactionHistory[msg.sender].push(Transaction({
            account: msg.sender,
            transactionType: "transfer_out",
            amount: _amount,
            timestamp: block.timestamp,
            counterparty: _to
        }));
        
        transactionHistory[_to].push(Transaction({
            account: _to,
            transactionType: "transfer_in",
            amount: _amount,
            timestamp: block.timestamp,
            counterparty: msg.sender
        }));
        
        emit Transfer(msg.sender, _to, _amount);
    }
    
    /**
     * @dev Get account balance
     */
    function getBalance() public view onlyAccountHolder returns (uint256) {
        return accounts[msg.sender].balance;
    }
    
    /**
     * @dev Get account information
     */
    function getAccountInfo() public view onlyAccountHolder returns (string memory name, uint256 balance, uint256 transactionCount) {
        Account memory account = accounts[msg.sender];
        return (account.name, account.balance, account.transactionCount);
    }
    
    /**
     * @dev Get transaction history
     */
    function getTransactionHistory() public view onlyAccountHolder returns (Transaction[] memory) {
        return transactionHistory[msg.sender];
    }
    
    /**
     * @dev Check if account exists
     */
    function accountExists(address _account) public view returns (bool) {
        return accounts[_account].exists;
    }
    
    /**
     * @dev Get total number of accounts
     */
    function getTotalAccounts() public view returns (uint256) {
        return accountList.length;
    }
    
    /**
     * @dev Get contract balance
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
