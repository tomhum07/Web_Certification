// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CertificateManager {
    address public owner;

    struct Certificate {
        string certHash;
        address studentWallet;
        uint256 issueDate;
        uint256 expirationDate; // Lưu thời hạn (0 nếu vĩnh viễn)
        bool isValid;           // Đánh dấu bằng thật hay đã bị thu hồi
        bool exists;
    }

    mapping(string => Certificate) private certificates;

    event CertificateIssued(string certHash, address indexed studentWallet, uint256 issueDate, uint256 expirationDate);
    event CertificateRevoked(string certHash);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // CẤP BẰNG
    function issueCertificate(string memory _hash, address _studentWallet, uint256 _expirationDate) public onlyOwner {
        require(!certificates[_hash].exists, "Certificate already exists!");
        
        certificates[_hash] = Certificate({
            certHash: _hash,
            studentWallet: _studentWallet,
            issueDate: block.timestamp,
            expirationDate: _expirationDate,
            isValid: true,
            exists: true
        });
        
        emit CertificateIssued(_hash, _studentWallet, block.timestamp, _expirationDate);
    }

    // XÁC THỰC BẰNG
    function verifyCertificate(string memory _hash) public view returns (bool, address, uint256, uint256) {
        require(certificates[_hash].exists, "Certificate not found");
        Certificate memory cert = certificates[_hash];
        
        return (cert.isValid, cert.studentWallet, cert.issueDate, cert.expirationDate);
    }

    // THU HỒI BẰNG (Dùng khi có sai sót)
    function revokeCertificate(string memory _hash) public onlyOwner {
        require(certificates[_hash].exists, "Certificate not found");
        certificates[_hash].isValid = false;
        
        emit CertificateRevoked(_hash);
    }
}