
# 1. List - Display First and Last Fruit
fruits = ["Apple", "Mango", "Banana", "Grapes", "Orange"]
print("All fruits:", fruits)
print("First fruit:", fruits[0])
print("Last fruit:", fruits[-1])


# 2. Arithmetic Operations
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))
print("Addition:", a + b)
print("Subtraction:", a - b)
print("Multiplication:", a * b)
if b != 0:
    print("Division:", a / b)
    print("Modulus:", a % b)
else:
    print("Cannot divide by zero")


# 3. Area and Perimeter of Rectangle
length = float(input("Enter length: "))
width = float(input("Enter width: "))
area = length * width
perimeter = 2 * (length + width)
print("Area:", area)
print("Perimeter:", perimeter)


# 4. Global and Local Variables
company = "ABC Technologies"

def employee():
    name = "Ravi"
    print("Employee:", name)
    print("Company:", company)

def update_company():
    global company
    company = "XYZ Technologies"

employee()
update_company()
print("Updated company:", company)


# 5. Search Employee ID Using For-Else
employees = [101, 102, 103, 104, 105]
search_id = int(input("Enter employee ID: "))

for eid in employees:
    if eid == search_id:
        print("Employee found")
        break
else:
    print("Employee not found")


# 6. Break and Continue
for i in range(1, 21):
    if i == 15:
        break
    if i % 3 == 0:
        continue
    print(i)


# 7. Multiplication Table
number = int(input("Enter a number: "))
for i in range(1, 11):
    print(f"{number} x {i} = {number * i}")


# 8. Print Even Numbers from 2 to 50 Using Range
for i in range(2, 51, 2):
    print(i)


# 9. Print Even Numbers from 1 to 50 Using If
for i in range(1, 51):
    if i % 2 == 0:
        print(i)


# 10. Print Numbers from 100 to 1 Using While Loop
i = 100
while i >= 1:
    print(i)
    i -= 1


# 11. Print Numbers from 1 to 100
for i in range(1, 101):
    print(i)


# 12. Simple Calculator Using Match-Case
a = float(input("Enter first number: "))
b = float(input("Enter second number: "))

print("1. Addition")
print("2. Subtraction")
print("3. Multiplication")
print("4. Division")

choice = int(input("Enter your choice: "))

match choice:
    case 1:
        print("Result:", a + b)
    case 2:
        print("Result:", a - b)
    case 3:
        print("Result:", a * b)
    case 4:
        if b != 0:
            print("Result:", a / b)
        else:
            print("Cannot divide by zero")
    case _:
        print("Invalid choice")


# 13. Login Validation Using Nested If
username = input("Enter username: ")
password = input("Enter password: ")

if username == "admin":
    if password == "admin123":
        print("Login successful")
    else:
        print("Incorrect password")
else:
    print("Invalid username")


# 14. Student Grade Calculation
marks = int(input("Enter student marks: "))

if marks < 0 or marks > 100:
    print("Invalid marks")
elif marks >= 90:
    print("Grade A")
elif marks >= 75:
    print("Grade B")
elif marks >= 60:
    print("Grade C")
elif marks >= 40:
    print("Grade D")
else:
    print("Fail")


# 15. Voting Eligibility
age = int(input("Enter your age: "))

if age >= 18:
    print("Eligible to vote based on age")
else:
    print("Not eligible to vote based on age")


# 16. Find Largest of Three Numbers
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))
c = int(input("Enter third number: "))

if a >= b and a >= c:
    print("Largest:", a)
elif b >= a and b >= c:
    print("Largest:", b)
else:
    print("Largest:", c)


# 17. Check Even or Odd
number = int(input("Enter a number: "))

if number % 2 == 0:
    print("Even number")
else:
    print("Odd number")


# 18. Check Positive, Negative or Zero
number = int(input("Enter a number: "))

if number > 0:
    print("Positive number")
elif number < 0:
    print("Negative number")
else:
    print("Zero")


# 19. Bitwise Operators
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))

print("AND:", a & b)
print("OR:", a | b)
print("XOR:", a ^ b)
print("Left Shift:", a << 1)
print("Right Shift:", a >> 1)


# 20. Membership Operator - Check Fruit Availability
fruits = ["Apple", "Mango", "Banana", "Orange"]
fruit = input("Enter fruit name: ")

if fruit in fruits:
    print("Fruit is available")
else:
    print("Fruit is not available")


# 21. Product Bill Calculation
product = input("Enter product name: ")
price = float(input("Enter product price: "))
quantity = int(input("Enter quantity: "))

total = price * quantity

print("Product:", product)
print("Total bill:", total)


# 22. Area and Perimeter of Rectangle
length = float(input("Enter length: "))
width = float(input("Enter width: "))

area = length * width
perimeter = 2 * (length + width)

print("Area:", area)
print("Perimeter:", perimeter)


# 23. Arithmetic Operations (Repeated)
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))

print("Addition:", a + b)
print("Subtraction:", a - b)
print("Multiplication:", a * b)

if b != 0:
    print("Division:", a / b)
    print("Modulus:", a % b)
else:
    print("Cannot divide by zero")


# 24. Tuple Operations
numbers = (10, 30, 50, 20, 40)

print("Length:", len(numbers))
print("Minimum:", min(numbers))
print("Maximum:", max(numbers))


# 25. String Operations
name = input("Enter student name: ")

print("Uppercase:", name.upper())
print("Lowercase:", name.lower())
print("Length:", len(name))
