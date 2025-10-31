// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title F1 MEV Pitstop Tracker (Vulnerable Demo)
 * @author Meghna
 * @notice This contract is intentionally written with a few weak points for auditing on SecuredApp.io
 * @dev Stores F1 pitstop data on-chain for demo of Web3 dashboard + audit express.
 */

contract PitstopTracker {
    struct Pitstop {
        uint256 carId;
        uint256 lapNumber;
        string tireType;
        string fuelStatus;
        uint256 timestamp;
    }

    Pitstop[] public pitstops;
    address public owner;

    // Potentially unsafe mapping (not used properly) - left for audit detection
    mapping(address => uint256) public pitstopCount;

    event PitstopAdded(uint256 indexed carId, uint256 lapNumber, string tireType, string fuelStatus, uint256 timestamp);

    constructor() {
        owner = msg.sender;
    }

    /**
     * @notice Add a pitstop record to the array.
     * @dev Intentionally lacks access control to test audit vulnerability detection.
     */
    function addPitstop(
        uint256 _carId,
        uint256 _lapNumber,
        string memory _tireType,
        string memory _fuelStatus
    ) public {
        Pitstop memory newPitstop = Pitstop({
            carId: _carId,
            lapNumber: _lapNumber,
            tireType: _tireType,
            fuelStatus: _fuelStatus,
            timestamp: block.timestamp
        });

        pitstops.push(newPitstop);
        pitstopCount[msg.sender] += 1;

        emit PitstopAdded(_carId, _lapNumber, _tireType, _fuelStatus, block.timestamp);
    }

    /**
     * @notice Fetch all pitstops recorded on-chain.
     * @dev This can become gas-expensive; included to simulate on-chain data loading.
     */
    function getAllPitstops() public view returns (Pitstop[] memory) {
        return pitstops;
    }

    /**
     * @notice Allows anyone to delete all pitstops (INSECURE, left for audit).
     * @dev Do NOT use in production — purposefully left unprotected for vulnerability scanning.
     */
    function clearAllPitstops() public {
        delete pitstops;
    }

    /**
     * @notice Transfers ownership — but missing onlyOwner modifier (for audit testing).
     */
    function transferOwnership(address newOwner) public {
        owner = newOwner;
    }
}
