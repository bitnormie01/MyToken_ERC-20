// SPDX-License-Identifier:MIT
pragma solidity ^0.8.28;

contract MyToken {
    //custom Errors:
    error InsufficientBalance(string _reason);
    error UnsufficientAllowance();
    error NotOwner();
    error NoMintOverMaxSupply();
    error ZeroAddress();
    //Events:
    event Transfer(address indexed _from, address indexed _to, uint256 _value);
    event Approval(address indexed _owner, address indexed _spender, uint256 _value);
    event MintedNewTokens(address _owner, uint256 _amount);

    mapping(address => uint256) private _balances;

    mapping(address => mapping(address => uint256)) private _allowance;

    //@token - Token variables
    string public name;
    string public symbol;
    uint8 public decimals; // ~ uint256❌ => uint8✅ (tiny gas optimization)
    uint256 public totalSupply;
    uint256 public immutable MAXSUPPLY; // <= 1 billion tokens
    address public owner;

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        //setting up our token details
        name = _name; //name of token
        symbol = _symbol; //symbol of token
        decimals = _decimals; //max decimal allowed for token
        MAXSUPPLY = 1_000_000_000 * 10 ** decimals;
        owner = msg.sender;

        //initialize owner tokens when deploying contract:
        //aderyn-ignore-next-line(large-numeric-literal)
        _mint(msg.sender, 1_000_000 * 10 ** uint256(_decimals)); // initialize 1 million tokens to owner
    }

    //@Internal - (By owner only)To mint tokens to account with defined amount
    function _mint(address account, uint256 amount) internal {
        if (account == address(0)) revert ZeroAddress(); //There should be minter

        totalSupply += amount; // mint new tokens equivalent to amount
        _balances[account] += amount; // mint new tokens to the specific address
    }

    //@Internal - Function to Burn number of tokens
    function _burn(address account, uint256 amount) internal {
        if (account == address(0)) revert ZeroAddress(); //There should be recepeint

        if (_balances[account] < amount) {
            revert InsufficientBalance("Insufficient balance");
        }
        _balances[account] -= amount; //first reduce the balance of sender(burner)
        totalSupply -= amount; // reduce the total supply with the burned amount

        emit Transfer(account, address(0), amount); //emit transfer tokens to 0x000... address
    }

    //@Public - Transfer token from token holder to specific user
    function transfer(address _to, uint256 _value) external returns (bool success) {
        if (_to == address(0)) revert ZeroAddress(); //There should be recepeint

        if (_balances[msg.sender] < _value) {
            revert InsufficientBalance("Unsufficient Balance! "); //sender should have token balance
        }

        _balances[msg.sender] -= _value; //first subtract the tokens from sender
        _balances[_to] += _value; // send the tokens to receiver

        emit Transfer(msg.sender, _to, _value); //emits the transfer event
        return true; //successfully transferred
    }

    function mint(uint256 amount) external {
        if (msg.sender != owner) revert NotOwner();

        //@notice: // no mint over max supply:
        if (totalSupply + amount > MAXSUPPLY) revert NoMintOverMaxSupply();
        _mint(msg.sender, amount);
        emit MintedNewTokens(msg.sender, amount);
    }

    //@Public - Approve tokens by owner to spender for specific number of tokens
    function approve(address _spender, uint256 _value) external returns (bool success) {
        // if (_balances[msg.sender] < _value)
        //     revert UnsufficientBalance("Insufficient balance"); // check Owner have balance
        // @MISTAKE************* ^^^^^^^ Wrong implementation according to EIP-20 ********
        if (_spender == address(0)) revert ZeroAddress(); //There should be recepeint

        require(_allowance[msg.sender][_spender] == 0 || _value == 0, "use increaseAllowance/decreaseAllowance");

        _allowance[msg.sender][_spender] = _value; // allowed spending by msg.sender to the spendor

        emit Approval(msg.sender, _spender, _value); //emit the event approval

        return true; //sucessfully approved
    }

    //@Public - transfer tokens by spendor of owner
    function transferFrom(address _from, address _to, uint256 _value) external returns (bool success) {
        if (_to == address(0)) revert ZeroAddress(); //There should be recepeint
        if (_allowance[_from][msg.sender] < _value) {
            revert UnsufficientAllowance(); //caller should have access on spending tokens
        }
        if (_balances[_from] < _value) {
            revert InsufficientBalance("Owner have insufficient balance"); //owner should have balance left
        }

        _balances[_from] -= _value; //subtract the balance from owner
        _allowance[_from][msg.sender] -= _value; //subtract allowed token balance of spender
        _balances[_to] += _value; //add the balance to recipient

        emit Transfer(_from, _to, _value); //emits the transfer event

        return true; //successfully transferred by spendor
    }

    //@public - To burn number of tokens of sender
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    function increaseAllowance(address spender, uint256 addValue) public returns (bool) {
        if (spender == address(0)) revert ZeroAddress(); //There should be recepeint

        _allowance[msg.sender][spender] += addValue;
        emit Approval(msg.sender, spender, _allowance[msg.sender][spender]); //emit the event approval

        return true;
    }

    function decreaseAllowance(address spender, uint256 decreaseValue) public returns (bool) {
        require(_allowance[msg.sender][spender] >= decreaseValue, "decreased below zero");

        if (spender == address(0)) revert ZeroAddress(); //There should be recepeint

        _allowance[msg.sender][spender] -= decreaseValue;
        emit Approval(msg.sender, spender, _allowance[msg.sender][spender]); //emit the event approval

        return true;
    }

    //GETTER FX:
    function allowance(address _owner, address _spender) public view returns (uint256) {
        return _allowance[_owner][_spender];
    }

    function balanceOf(address _holder) public view returns (uint256) {
        return _balances[_holder];
    }
}

//------------------------by @bitnormie01
