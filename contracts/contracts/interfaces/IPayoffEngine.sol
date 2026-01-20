// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IPayoffEngine {
    function calculatePayoff(bytes32 productId, address recipient) external;
}
