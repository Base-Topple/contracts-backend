// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title Simple Staking (minimal)
/// @notice Users deposit ETH to stake. They can withdraw their stake. Owner can collect a small fee.
contract Staking {
    address public owner;
    uint256 public feeBasisPoints; // e.g., 50 = 0.5%
    mapping(address => uint256) public balances;
    uint256 public totalStaked;

    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount, uint256 fee);
    event FeeChanged(uint256 newFeeBps);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor(uint256 _feeBasisPoints) {
        owner = msg.sender;
        feeBasisPoints = _feeBasisPoints;
    }

    receive() external payable {
        // allow direct deposits to stake
        _stake(msg.sender, msg.value);
    }

    function stake() external payable {
        require(msg.value > 0, "zero");
        _stake(msg.sender, msg.value);
    }

    function _stake(address who, uint256 amount) internal {
        balances[who] += amount;
        totalStaked += amount;
        emit Staked(who, amount);
    }

    /// @notice withdraws `amount` (or all if amount == balances[msg.sender]) minus fee
    function withdraw(uint256 amount) external {
        uint256 bal = balances[msg.sender];
        require(bal > 0, "no balance");

        uint256 toWithdraw = amount;
        if (amount == 0 || amount > bal) {
            toWithdraw = bal;
        }

        // compute fee
        uint256 fee = (toWithdraw * feeBasisPoints) / 10000;
        uint256 payout = toWithdraw - fee;

        balances[msg.sender] = bal - toWithdraw;
        totalStaked -= toWithdraw;

        // send payout
        (bool sent, ) = msg.sender.call{value: payout}("");
        require(sent, "payout failed");

        // send fee to owner
        if (fee > 0) {
            (bool feeSent, ) = owner.call{value: fee}("");
            require(feeSent, "fee send failed");
        }

        emit Withdrawn(msg.sender, payout, fee);
    }

    /* Owner functions */
    function setFee(uint256 _bps) external onlyOwner {
        require(_bps <= 1000, "max 10%"); // safety cap
        feeBasisPoints = _bps;
        emit FeeChanged(_bps);
    }

    function recoverETH(uint256 amount) external onlyOwner {
        uint256 bal = address(this).balance;
        require(amount <= bal, "not enough");
        (bool sent, ) = owner.call{value: amount}("");
        require(sent, "recover failed");
    }

    /* View helpers */
    function balanceOf(address who) external view returns (uint256) {
        return balances[who];
    }
}
