
#!/bin/bash

# Ask user for age
read -p "Enter your age: " age

# Check if age is 16 or higher
if [ "$age" -ge 16 ]; then
    echo "You are allowed to drink alcohol."

else
    years=$((16 - age))
    echo "You have to wait $years years before you are allowed to drink alcohol."
fi

# Calculate statistical beer consumption for users 18+
if [ "$age" -ge 18 ]; then
    beer=$((age - 18))
    consumption=$((beer * 100))

    echo "Based on statistics, you have consumed approximately $consumption liters of beer."
fi

