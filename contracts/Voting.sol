// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DecentralisedVoting {
    address public owner;
    uint256 public fee = 0.1 ether; // Public so voters can check the fee

    struct Candidate {
        string name;
        uint256 voteCount;
        address payable wallet; // Fixed type to address payable
    }
    struct Voter {
        address voterID;
        address selectedCandidateByVoter;
    }
    

    Candidate[] public candidates;
    Voter[] public voters;
    // at contract level (top, with other variables)
    Voter[] public winningVoters;

    constructor() {
        owner = msg.sender;
    }

    

    function landCandidate(string memory _names) public  payable { // the candidate lands in, and then pays 1eth
        require(candidates.length <= 10, "all the candidates have already registered");
        require(msg.value == 1 ether, "Nikal le bhikmange leader");
        for (uint i = 0; i < candidates.length; i++) 
        {
            require(candidates[i].wallet != msg.sender, "Kitni bar ayega bhai, ja mera baccha, jakr soja!");
        }
        candidates.push(Candidate({
            name: _names,
            voteCount: 0,
            wallet: payable (msg.sender)
        }));
        
        
    }

    function casteVote(address  _selectedCandidateByVoter) public payable  {
        require(msg.value == 0.1 ether, "U must pay exact 0.1 eth");
        bool validVote = false;
        for(uint i = 0; i < candidates.length; i++){
            if( _selectedCandidateByVoter == candidates[i].wallet ) {
                validVote = true;
            }
        }
        require(validVote, "Invalid address");
        require(voters.length != 100, "100 voters have already voted, pls wait for next round");
        for (uint i = 0; i < voters.length; i++) {
            require(voters[i].voterID != msg.sender, "Already voted");
        }   
        // should not be a voter
        
        for ( uint256 i = 0; i < candidates.length; i++) 
        {
            if (candidates[i].wallet == _selectedCandidateByVoter) {
                candidates[i].voteCount++;
            }
        }

        voters.push(
            Voter(
                {
                    voterID: msg.sender, 
                    selectedCandidateByVoter: _selectedCandidateByVoter
                }
            )
        );

        if (voters.length == 100) {
            // check if user has enough gas for our so many loops
            // find the candidate with max voteCount
            // pay 20% of total amount we have collected from voters+candiates to winning candidate
            // pay 10% of total amount to owner
            // pay the rest all to voters of winning candidates EQUALLY

            require(gasleft() >= 300000, "Bhai gas limit badha kar aa, varna transaction fat jayegi!");
            address winner;
            uint maxVoteCount = 0;
            for(uint i =0; i<candidates.length; i++){
                if (candidates[i].voteCount > maxVoteCount) {
                    winner = candidates[i].wallet;
                    maxVoteCount = candidates[i].voteCount;
                }
            }
            // find the array of winningvoters

            for(uint i = 0; i < voters.length; i++){
                if(voters[i].selectedCandidateByVoter == winner){
                    winningVoters.push(voters[i]);
                }
            }

            

            uint256 total = address(this).balance;
            bool success;
            ( success, ) = payable(winner).call{value: total*20/100}("");
            require(success, "Winner payment failed");
            ( success, ) = payable(owner).call{value: total*10/100}("");
            require(success, "Owner payment failed");
            total = address(this).balance;
            
            if (winningVoters.length > 0) {
                for (uint i = 0; i < winningVoters.length; i++){
                    ( success, ) = payable(winningVoters[i].voterID).call{value: total/winningVoters.length}("");
                    require(success, "Payment of a user failed");

                }
                if(address(this).balance != 0){
                    (success, ) = payable(owner).call{value: address(this).balance}("");
                }
            }
        }

    }
}