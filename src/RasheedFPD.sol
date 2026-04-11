// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract RasheedFPD {
    receive() external payable {}

    fallback() external payable {}

    //Status
    enum Role {
        Member,
        Admin
    }

    //state variable
    uint256 public nextTokenId;
    uint256 public totalSupply;
    uint256 public decimals;
    string public name;
    string public symbol;
    string public nameNFT = "EnthuNFT";
    string public symbolNFT = "ETU";
    address public owner;

    //mappings
    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;
    mapping(address => Role) public roles;
    mapping(uint256 => address) public owners;
    mapping(uint256 => string) public tokenURIs;

    //Constructor - to be declared before deployment
    constructor(uint256 initialSupply) {
        name = "Rasheed";
        symbol = "Rash";
        decimals = 18;
        owner = msg.sender;

        balances[msg.sender] = initialSupply;
        totalSupply = initialSupply;
    }

    //errors
    error InsufficientBalance();
    error InsufficientFund();
    error InvalidAddress();
    error invalidAmount();
    error AllowanceExceeded();
    error notAdmin();
    error dontHavePermission();
    error transactionFailed();

    //modifiers
    modifier onlyAdmin() {
        if (msg.sender != owner && roles[msg.sender] != Role.Admin) {
            revert notAdmin();
        }
        _;
    }
    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert dontHavePermission();
        }
        _;
    }

    //events
    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );

    //functions
    function balanceOf(address account) public view returns (uint256) {
        return balances[account];
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        if (to == address(0)) {
            revert InvalidAddress();
        }
        if (balances[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        balances[msg.sender] -= amount;
        balances[to] += amount;

        emit Transfer(msg.sender, to, amount);

        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        allowances[msg.sender][spender] = amount;

        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function allowance(
        address ownerr,
        address spender
    ) public view returns (uint256) {
        return allowances[ownerr][spender];
    }

    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) public returns (bool) {
        require(balances[from] >= amount, InsufficientFund());
        require(allowances[from][msg.sender] >= amount, AllowanceExceeded());

        balances[from] -= amount;
        balances[to] += amount;

        allowances[from][msg.sender] -= amount;

        emit Transfer(from, to, amount);

        return true;
    }

    function mint(address to, uint256 amount) public onlyAdmin {
        totalSupply += amount;

        balances[to] += amount;

        emit Transfer(address(0), to, amount);
    }

    function burn(address to, uint256 amount) public onlyAdmin {
        require(balances[msg.sender] >= amount, InsufficientFund());

        totalSupply -= amount;

        balances[to] -= amount;

        emit Transfer(to, address(0), amount);
    }

    function Deposit() public payable {
        require(msg.value > 0, invalidAmount());

        balances[msg.sender] += msg.value;
    }

    function setRole(address user, Role _role) public {
        roles[user] = _role;
    }

    function Withdraw(uint256 amount) public payable {
        require(amount <= balances[msg.sender], invalidAmount());
        require(roles[msg.sender] == Role.Admin, notAdmin());

        balances[msg.sender] -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, transactionFailed());
    }

    function tokenURI(uint256 tokenId) external view returns (string memory) {
        return tokenURIs[tokenId];
    }

    function mintNFT(string memory uri) public onlyOwner {
        uint256 tokenId = nextTokenId;

        nextTokenId++;

        owners[tokenId] = msg.sender;

        balances[msg.sender]++;

        tokenURIs[tokenId] = uri;

        emit Transfer(address(0), msg.sender, tokenId);
    }
}
