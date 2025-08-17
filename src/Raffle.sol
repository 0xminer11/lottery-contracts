// SPDX 

pragma solidity ^0.8.19;

import {VRFConsumerBaseV2Plus} from "../lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "../lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

contract Raffle is VRFConsumerBaseV2Plus {

/*
    Errors
*/
error Raffle__SendMoreETHtoRaffle();

/*
    State Variables
*/
    uint256 private immutable i_enteranceFee;
    uint256 public s_subscriptionId;
// @dev duration of the lottery interval
    uint256 private immutable i_interval;
    address payable[] private s_players;
    uint256 private s_lastTimestamp;
    // address public vrfCoordinator = 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B;
    bytes32 public s_keyHash =0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;
    uint32 public callbackGasLimit = 40000;
    uint16 public requestConfirmations = 3;
    uint32 public numWords = 1;
/*
    Events
*/
event EnteredRaffle(address indexed player);


constructor(uint256 _entranceFee,uint256 _interval,uint256 subscriptionId,address vrfCoordinator) 
VRFConsumerBaseV2Plus(vrfCoordinator){
    i_enteranceFee = _entranceFee;
    i_interval = _interval;
    s_lastTimestamp = block.timestamp;
    s_subscriptionId = subscriptionId;
}

/*
    Functions
*/
function enterRaffle() payable external {
    if(msg.value < i_enteranceFee){
        revert Raffle__SendMoreETHtoRaffle();
    }

    s_players.push(payable(msg.sender));
    emit EnteredRaffle(msg.sender);
}


function pickWinner() external returns(uint256 requestId) {

    if((block.timestamp - s_lastTimestamp) > i_interval){
        revert();
    }

    requestId = s_vrfCoordinator.requestRandomWords(
            VRFV2PlusClient.RandomWordsRequest({
                keyHash: s_keyHash,
                subId: s_subscriptionId,
                requestConfirmations: requestConfirmations,
                callbackGasLimit: callbackGasLimit,
                numWords: numWords,
                extraArgs: VRFV2PlusClient._argsToBytes(
                    // Set nativePayment to true to pay for VRF requests with Sepolia ETH instead of LINK
                    VRFV2PlusClient.ExtraArgsV1({nativePayment: false})
                )
            })
        );
}

function fulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) internal override {}


// Getter Functions

function getEnteranceFee() external view returns (uint256){
    return i_enteranceFee;
}

}



