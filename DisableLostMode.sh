#!/bin/bash


####################################################################################################
#
# THIS SCRIPT IS NOT AN OFFICIAL PRODUCT OF JAMF SOFTWARE
# AS SUCH IT IS PROVIDED WITHOUT WARRANTY OR SUPPORT
#
# BY USING THIS SCRIPT, YOU AGREE THAT JAMF SOFTWARE
# IS UNDER NO OBLIGATION TO SUPPORT, DEBUG, OR OTHERWISE
# MAINTAIN THIS SCRIPT
#
####################################################################################################
#
# DESCRIPTION
# 
# This resolves an issue where lost mode is not able to be disabled in the 
#Jamf Pro GUI after enabling.
#
####################################################################################################

# Variables
jamfUrl="https://yourInstance.jamfcloud.com" # Replace with your Jamf Pro URL
apiUser="yourApiUser" # Replace with your API username
apiPassword="yourApiPassword" # Replace with your API password
deviceId="30" # Replace with the device ID
endpoint="/JSSResource/mobiledevicecommands/command/DisableLostMode/id/$deviceId" # Endpoint for the POST call

# 1. Get Bearer Token
tokenResponse=$(curl -su "$apiUser:$apiPassword" -X POST "$jamfUrl/api/v1/auth/token" -H "Accept: application/json")
bearerToken=$(echo "$tokenResponse" | jq -r '.token')

# Check if token was retrieved successfully
if [ -z "$bearerToken" ] || [ "$bearerToken" == "null" ]; then
  echo "Failed to retrieve Bearer Token. Response: $tokenResponse"
  exit 1
fi

echo "Bearer Token Retrieved: $bearerToken"

# 2. Run the POST API Command to Disable Lost Mode
postResponse=$(curl --request POST \
  --url "$jamfUrl$endpoint" \
  --header "Authorization: Bearer $bearerToken" \
  --header "Content-Type: application/xml")

# Output the response
echo "API Response:"
echo "$postResponse"

# 3. Expire the token (optional for security)
invalidateResponse=$(curl -sk -X POST "$jamfUrl/api/v1/auth/invalidate-token" \
  -H "Authorization: Bearer $bearerToken")

echo "Bearer Token Invalidated: $invalidateResponse"
