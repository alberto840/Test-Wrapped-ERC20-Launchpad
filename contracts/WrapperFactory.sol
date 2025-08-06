// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import "./TokenWrapped.sol";

contract WrapperFactory is Initializable, UUPSUpgradeable, AccessControlUpgradeable {

    address public wrappedImplementation; 
    address public feeReceiver;
    uint256 public feeOnDeposit;
    
    bytes32 public constant ADMINISTRATOR_ROLE = keccak256("ADMINISTRATOR_ROLE");
    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");
    bytes32 public constant TREASURER_ROLE = keccak256("TREASURER_ROLE");

    mapping(address => address) public launchedWrappers;

    function initialize(address defaultAdmin, address _wrappedImplementation) public initializer {
        __AccessControl_init();
        __UUPSUpgradeable_init();
        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        wrappedImplementation = _wrappedImplementation;
    }

    function deployWrappedToken(
        address _underlyingToken,
        string memory _name,
        string memory _symbol
    ) external returns (address proxyAddress) {
        require(launchedWrappers[_underlyingToken] == address(0), "Token was wrapped");

        ERC1967Proxy proxyInstance = new ERC1967Proxy(wrappedImplementation, "");
        proxyAddress = address(proxyInstance);

        TokenWrapped(proxyAddress).initialize(
            _underlyingToken,
            feeOnDeposit,
            address(this),
            _name,
            _symbol
        );

        launchedWrappers[_underlyingToken] = proxyAddress;
    }
    
    function setFeeOnDeposit(uint256 newFee) public onlyRole(OPERATOR_ROLE) {
        feeOnDeposit = newFee;
    }

    function setFeeReceiver(address newReceiver) public onlyRole(TREASURER_ROLE) {
        feeReceiver = newReceiver;
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(ADMINISTRATOR_ROLE) {}
}