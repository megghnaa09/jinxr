// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerablePool {
    mapping(address => uint256) public balances;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);

    // deposit ETH
    function deposit() external payable {
        require(msg.value > 0, "No ETH");
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    // vulnerable withdraw: sends funds before updating balance -> reentrancy
    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");

        // Vulnerable pattern: external call before state update
        (bool sent, ) = payable(msg.sender).call{value: amount}("");
        require(sent, "Failed to send ETH");

        balances[msg.sender] -= amount; // state update AFTER external call -> reentrancy
        emit Withdraw(msg.sender, amount);
    }

    // helper: view pool balance
    function poolBalance() external view returns (uint256) {
        return address(this).balance;
    }

    // fallback to accept ETH
    receive() external payable {}
}
