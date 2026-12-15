
# ==========================================
# 1. BST - BINARY SEARCH TREE
# ==========================================

class Node:
    def __init__(self, data):
        self.data = data
        self.left = self.right = None


def insert(root, data):
    if root is None:
        return Node(data)

    if data < root.data:
        root.left = insert(root.left, data)
    elif data > root.data:
        root.right = insert(root.right, data)

    return root


def inorder(root):
    if root:
        inorder(root.left)
        print(root.data, end=" ")
        inorder(root.right)


def preorder(root):
    if root:
        print(root.data, end=" ")
        preorder(root.left)
        preorder(root.right)


def postorder(root):
    if root:
        postorder(root.left)
        postorder(root.right)
        print(root.data, end=" ")


def search(root, key):
    if root is None:
        return False

    if root.data == key:
        return True

    if key < root.data:
        return search(root.left, key)

    return search(root.right, key)


root = None

for data in [50, 30, 70, 20, 40, 60, 80]:
    root = insert(root, data)

print("Inorder:")
inorder(root)

print("\nPreorder:")
preorder(root)

print("\nPostorder:")
postorder(root)

print("\nSearch 40:", search(root, 40))
print("Search 90:", search(root, 90))


# ==========================================
# 2. HASH TABLE - CHAINING
# ==========================================

class HashTable:
    def __init__(self, size):
        self.size = size
        self.table = [[] for _ in range(size)]

    def hash_function(self, key):
        return key % self.size

    def insert(self, key, value):
        index = self.hash_function(key)

        for i, (sid, name) in enumerate(self.table[index]):
            if sid == key:
                self.table[index][i] = (key, value)
                return

        self.table[index].append((key, value))

    def search(self, key):
        index = self.hash_function(key)

        for sid, name in self.table[index]:
            if sid == key:
                return name

        return None

    def display(self):
        for i, bucket in enumerate(self.table):
            print(i, ":", bucket)


data = {
    101: "Rahul",
    106: "Priya",
    102: "Kiran",
    111: "Anjali",
    103: "Arjun"
}

students = HashTable(5)

for key, value in data.items():
    students.insert(key, value)

students.display()

print("Search 106:", students.search(106))
print("Search 110:", students.search(110))


# ==========================================
# 3. HASHING USING PYTHON DICTIONARY
# ==========================================

student_dict = {
    101: "Rahul",
    106: "Priya",
    102: "Kiran",
    111: "Anjali",
    103: "Arjun"
}

print(student_dict.get(106))


# ==========================================
# 4. BFS - TOPOLOGICAL SORTING
# ==========================================

from collections import deque


def learning_order(graph):
    indegree = {course: 0 for course in graph}

    for course in graph:
        for neighbour in graph[course]:
            indegree[neighbour] += 1

    queue = deque()

    for course in indegree:
        if indegree[course] == 0:
            queue.append(course)

    order = []

    while queue:
        course = queue.popleft()
        order.append(course)

        for neighbour in graph[course]:
            indegree[neighbour] -= 1

            if indegree[neighbour] == 0:
                queue.append(neighbour)

    if len(order) != len(graph):
        return "Circular prerequisite detected"

    return order


graph = {
    "Python": ["FastAPI"],
    "SQL": ["FastAPI"],
    "FastAPI": ["Full Stack"],
    "React": ["Full Stack"],
    "Full Stack": []
}

print(learning_order(graph))


# ==========================================
# 5. DFS - CYCLE DETECTION
# ==========================================

def has_cycle(graph):
    state = {course: 0 for course in graph}

    def dfs(course):
        if state[course] == 1:
            return True

        if state[course] == 2:
            return False

        state[course] = 1

        for neighbour in graph[course]:
            if dfs(neighbour):
                return True

        state[course] = 2
        return False

    for course in graph:
        if dfs(course):
            return True

    return False


graph = {
    "Python": ["FastAPI"],
    "FastAPI": ["Full Stack"],
    "Full Stack": ["Python"]
}

print("Circular prerequisite:", has_cycle(graph))


# ==========================================
# 6. TWO POINTERS - FIND PAIR
# ==========================================

def find_pair(scores, target):
    left = 0
    right = len(scores) - 1

    while left < right:
        total = scores[left] + scores[right]

        if total == target:
            return scores[left], scores[right]

        elif total < target:
            left += 1

        else:
            right -= 1

    return None


scores = [20, 30, 40, 50, 60, 70, 80]
target = 90

result = find_pair(scores, target)

print("Pair:", result)


# ==========================================
# 7. SLIDING WINDOW - MAXIMUM AVERAGE
# ==========================================

def max_average(marks, k):
    if k <= 0 or k > len(marks):
        return None

    window_sum = sum(marks[i] for i in range(k))
    max_sum = window_sum

    for i in range(k, len(marks)):
        window_sum = window_sum - marks[i - k] + marks[i]
        max_sum = max(max_sum, window_sum)

    return max_sum / k


marks = [60, 70, 80, 90, 50, 100, 85]
k = 3

print("Maximum average:", max_average(marks, k))

