// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract RasheedFPD {
    receive() external payable {}

    fallback() external payable {}

    enum Role {
        Member,
        Admin
    }

    //state variable
    uint256 public nextTokenId;
    string public name;
    string public symbol;
    uint256 public decimals;
    address public owner;

    //state*private
    uint256 private _totalSupply;
    string private Name = "EnthuNFT";
    string private Symbol = "ETU";

    //mappings
    mapping(address => uint256) private balances;
    mapping(address => mapping(address => uint256)) private allowances;
    mapping(address => Role) public roles;
    mapping(uint256 => address) private owners;
    mapping(uint256 => string) private tokenURIs;

    //Constructor - to be declared before deployment
    constructor(uint256 initialSupply) {
        name = "Rasheed";
        symbol = "Rash";
        decimals = 18;
        owner = msg.sender;

        balances[msg.sender] = initialSupply;
        //_totalSupply = 5000000;
    }

    //modifiers
    modifier onlyAdmin() {
        require(msg.sender == owner, notAdmin());
        _;
    }
    modifier onlyOwner() {
        require(msg.sender == owner, dontHavePermission());
        _;
    }

    //events
    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );

    //errors
    error InsufficientBalance();
    error InsufficientFund();
    error InvalidAddress();
    error AllowanceExceeded();
    error notAdmin();
    error dontHavePermission();

    //functions
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return balances[account];
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        require(balances[msg.sender] >= amount, InsufficientBalance());
        require(to != address(0), InvalidAddress());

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

    function increaseAllowance(
        address spender,
        uint256 addedValue
    ) public returns (bool) {}

    function decreaseAllowance(
        address spender,
        uint256 subtractedValue
    ) public returns (bool) {}

    function mint(address to, uint256 amount) public onlyAdmin {
        _totalSupply += amount;

        balances[to] += amount;

        emit Transfer(address(0), to, amount);
    }

    function burn(address to, uint256 amount) public onlyAdmin {
        require(balances[msg.sender] >= amount, InsufficientFund());

        _totalSupply -= amount;

        balances[to] -= amount;

        emit Transfer(to, address(0), amount);
    }

    function Deposit() public payable {
        require(msg.value > 0, "Invalid Amount");

        balances[msg.sender] += msg.value;
    }

    function setRole(address user, Role _role) public {
        roles[user] = _role;
    }

    function Withdraw(uint256 amount) public payable {
        require(msg.value < 0, "Invalid Amount");
        require(roles[msg.sender] == Role.Admin, "Not An Admin");

        balances[msg.sender] -= msg.value;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transaction failed");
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
