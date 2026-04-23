// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VerifikasiResep {

    address public owner;

    constructor() {
        owner = msg.sender;
    }

    // Struktur data resep
    struct Resep {
        address dokter;
        string hashResep;
        bool valid;
    }

    // Mapping ID resep ke data resep
    mapping(uint => Resep) public daftarResep;
    uint public jumlahResep;

    // Event untuk logging
    event ResepDibuat(uint id, address dokter, string hashResep);
    event ResepDiverifikasi(uint id, bool status);

    // Modifier hanya dokter
    modifier hanyaDokter() {
        require(msg.sender == owner, "Hanya dokter yang boleh!");
        _;
    }

    // 1. Dokter membuat resep (hash)
    function buatResep(string memory _hashResep) public hanyaDokter {
        jumlahResep++;

        daftarResep[jumlahResep] = Resep({
            dokter: msg.sender,
            hashResep: _hashResep,
            valid: true
        });

        emit ResepDibuat(jumlahResep, msg.sender, _hashResep);
    }

    // 2. Apotek memverifikasi resep
    function verifikasiResep(uint _id, string memory _hashResep) public view returns (bool) {
        require(_id > 0 && _id <= jumlahResep, "Resep tidak ditemukan");

        Resep memory r = daftarResep[_id];

        // Bandingkan hash
        if (keccak256(abi.encodePacked(r.hashResep)) == keccak256(abi.encodePacked(_hashResep)) && r.valid) {
            return true;
        } else {
            return false;
        }
    }

    // 3. Dokter bisa membatalkan resep
    function batalkanResep(uint _id) public hanyaDokter {
        require(_id > 0 && _id <= jumlahResep, "Resep tidak ditemukan");

        daftarResep[_id].valid = false;
    }
}