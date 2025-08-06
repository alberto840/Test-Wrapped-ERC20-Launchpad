// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/draft-ERC20PermitUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

interface IWrapperFactory {
    function getFeeReceiver() external view returns (address);
}

contract TokenWrapped is Initializable, ERC20Upgradeable, ERC20PermitUpgradeable {
    
    address public underlyingToken;
    
    uint256 public feeOnDeposit;
    
    IWrapperFactory public factory;

    function initialize(
        address _underlyingToken,
        uint256 _feeOnDeposit,
        address _factory,
        string memory _name,
        string memory _symbol
    ) public initializer {
        __ERC20_init(_name, _symbol);
        __ERC20Permit_init(_name);
        underlyingToken = _underlyingToken;
        feeOnDeposit = _feeOnDeposit;
        factory = IWrapperFactory(_factory);
    }

    function deposit(uint256 amount) public {
        require(IERC20(underlyingToken).transferFrom(msg.sender, address(this), amount), "Transfer failed");

        //con base 10000
        uint256 fee = (amount * feeOnDeposit) / 10000;
        uint256 amountToMint = amount - fee;

        address feeReceiver = factory.getFeeReceiver();
        if (fee > 0) {
            require(IERC20(underlyingToken).transfer(feeReceiver, fee), "Transfer failed, fee");
        }

        _mint(msg.sender, amountToMint);
    }
    
    function withdraw(uint256 amount) public {
        _burn(msg.sender, amount);
        require(IERC20(underlyingToken).transfer(msg.sender, amount), "Transfer failed");
    }
}