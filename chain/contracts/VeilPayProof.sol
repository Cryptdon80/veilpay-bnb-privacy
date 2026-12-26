// SPDX-License-Identifier: BSD-3-Clause-Clear
pragma solidity ^0.8.27;

import {FHE, euint64, ebool, externalEuint64} from "@fhevm/solidity/lib/FHE.sol";
import {ZamaMultiChainConfig} from "@fhevm/solidity/config/ZamaConfig.sol";

/// @title VeilPayProof
/// @notice Testnet proof: invoice and paid amounts stay encrypted (Zama FHE).
/// The chain stores a public commitment, the parties, and an encrypted
/// paid-enough flag only the parties can decrypt.
/// @dev ZamaMultiChainConfig wires the coprocessor for the deployment chain,
/// including BNB Smart Chain testnet (chainId 97). TESTNET ONLY.
contract VeilPayProof is ZamaMultiChainConfig {
    struct Invoice {
        address payer;
        address payee;
        bytes32 commitment;
        euint64 encryptedAmount;
        ebool paidEnough;
        bool exists;
        bool paymentRecorded;
    }
    mapping(bytes32 => Invoice) private _invoices;
    event InvoiceCreated(bytes32 indexed invoiceId, address indexed payer, address indexed payee, bytes32 commitment);
    event PaymentRecorded(bytes32 indexed invoiceId, address indexed payer);
    error InvoiceAlreadyExists();
    error InvoiceNotFound();
    error OnlyPayer();
    error ZeroPayee();

    function createInvoice(bytes32 invoiceId, address payee, bytes32 commitment, externalEuint64 encryptedAmount, bytes calldata inputProof) external {
        if (payee == address(0)) revert ZeroPayee();
        Invoice storage inv = _invoices[invoiceId];
        if (inv.exists) revert InvoiceAlreadyExists();
        inv.payer = msg.sender;
        inv.payee = payee;
        inv.commitment = commitment;
        inv.encryptedAmount = FHE.fromExternal(encryptedAmount, inputProof);
        inv.exists = true;
        FHE.allowThis(inv.encryptedAmount);
        FHE.allow(inv.encryptedAmount, msg.sender);
        FHE.allow(inv.encryptedAmount, payee);
        emit InvoiceCreated(invoiceId, msg.sender, payee, commitment);
    }

    function recordPayment(bytes32 invoiceId, externalEuint64 encryptedPaid, bytes calldata inputProof) external {
        Invoice storage inv = _invoices[invoiceId];
        if (!inv.exists) revert InvoiceNotFound();
        if (msg.sender != inv.payer) revert OnlyPayer();
        euint64 paid = FHE.fromExternal(encryptedPaid, inputProof);
        inv.paidEnough = FHE.ge(paid, inv.encryptedAmount);
        inv.paymentRecorded = true;
        FHE.allowThis(inv.paidEnough);
        FHE.allow(inv.paidEnough, inv.payer);
        FHE.allow(inv.paidEnough, inv.payee);
        emit PaymentRecorded(invoiceId, msg.sender);
    }

    function getInvoice(bytes32 invoiceId) external view returns (address payer, address payee, bytes32 commitment, bool exists, bool paymentRecorded) {
        Invoice storage inv = _invoices[invoiceId];
        return (inv.payer, inv.payee, inv.commitment, inv.exists, inv.paymentRecorded);
    }
    function encryptedAmountOf(bytes32 invoiceId) external view returns (euint64) { return _invoices[invoiceId].encryptedAmount; }
    function paidEnoughOf(bytes32 invoiceId) external view returns (ebool) { return _invoices[invoiceId].paidEnough; }
}
