//SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract Election
{
    address public owner;
    bool isVotingOver;
    string[] public electors;
    uint256 public maxVotes;
    uint256 totalVotes;
    uint256 public electionTime;
    mapping(address => bool) public userVotes;
    mapping(uint256 => uint256) public numberOfVotes;
    
    event voted(uint256 _index, address _voter);
    event voteStoped();
    event voteResumed();

    error onlyOwnerAllowed();
    error electorDoesNotExist(uint256 _pickedElector, uint256 _totalElectors);
    error MustBeLater();

    constructor(string[] memory _electors, uint256 _maxVotes, uint256 _electionTime)
    {
        owner = msg.sender;
        maxVotes = _maxVotes;
        electionTime = _electionTime;
        electors = _electors;
        electionTime = block.timestamp + _electionTime;
    }

    function getLeader() public view returns(uint256)
    {
        uint256 leaderIndex;
        
        for(uint256 i = 0; i < electors.length; ++i)
        {
            if(numberOfVotes[leaderIndex] < numberOfVotes[i])
                leaderIndex = i;
        }

        return leaderIndex;
    }

    function vote(uint256 _number) public {
        require(userVotes[msg.sender]==false, "Your address can't vote");
        require(_number < electors.length, electorDoesNotExist(_number, electors.length));
        require(totalVotes < maxVotes, "Max votes has been reached");
        require(msg.sender != owner, "Owner can't vote");
        require(block.timestamp < electionTime, "Voting is over");

        userVotes[msg.sender] = true;
        numberOfVotes[_number] += 1;
        totalVotes += 1;

        emit voted(_number, msg.sender);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, onlyOwnerAllowed());
        _;
    }

    function stopVote() public onlyOwner {
        electionTime = block.timestamp;

        emit voteStoped();
    }

    function resetMaxVotes(uint256 _newMaxVotes) public onlyOwner {
        require(_newMaxVotes > maxVotes, "you can't decrease maxVotes");
        maxVotes = _newMaxVotes;

        emit voteResumed();
    }

    function resetEndTime(uint256 _newEndTime) public onlyOwner {
        require(_newEndTime > electionTime, MustBeLater());
        electionTime = _newEndTime;
        emit voteResumed();
    }
}
