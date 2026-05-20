// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract ManualToken {
    mapping(address => uint256) private s_balances;
    mapping(address => mapping(address => uint256)) private s_allowances;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );

    constructor() {
        s_balances[msg.sender] = 100 ether;
    }

    function name() public pure returns (string memory) {
        return "ManualToken";
    }

    function symbol() public pure returns (string memory) {
        return "MTK";
    }

    function totalSupply() public pure returns (uint256) {
        return 100 ether;
    }

    function decimals() public pure returns (uint8) {
        return 18;
    }

    function balanceOf(address _owner) public view returns (uint256) {
        return s_balances[_owner];
    }

    function transfer(address _to, uint256 amount) public {
        require(_to != address(0), "Cannot transfer to zero address");
        require(s_balances[msg.sender] >= amount, "Insufficient balance");
        uint previousBalance = balanceOf(msg.sender) + balanceOf(_to);
        s_balances[msg.sender] -= amount;
        s_balances[_to] += amount;
        require(s_balances[msg.sender] + s_balances[_to] == previousBalance);
        emit Transfer(msg.sender, _to, amount);
    }

    function approve(address _spender, uint256 _amount) public returns (bool) {
        s_allowances[msg.sender][_spender] = _amount;
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    function allowance(
        address _owner,
        address _spender
    ) public view returns (uint256) {
        return s_allowances[_owner][_spender];
    }

    function transferFrom(
        address _from,
        address _to,
        uint256 _amount
    ) public returns (bool) {
        require(_to != address(0), "Cannot transfer to zero address");
        require(s_balances[_from] >= _amount, "Insufficient balance");
        require(
            s_allowances[_from][msg.sender] >= _amount,
            "Not enough allowance"
        );
        s_allowances[_from][msg.sender] -= _amount;
        s_balances[_from] -= _amount;
        s_balances[_to] += _amount;
        emit Transfer(_from, _to, _amount);
        return true;
    }
}
