# Ruby classes

# SmartQueue and SmartStack

Lightweight, dependency-free Ruby data structures for efficient FIFO and LIFO workflows.

These classes were designed for algorithmic code and general-purpose Ruby usage where you want a simple API, predictable behavior, and better performance characteristics than using `Array#shift` repeatedly for queues.

- `SmartQueue`: a FIFO queue backed by an array plus a moving head index.
- `SmartStack`: a LIFO stack backed by a plain array.
- Both include `Enumerable`.
- Both support fluent mutation methods that return `self` where appropriate.
- Both are small enough to vendor directly into coding challenge, script, or library projects.

## Motivation

### Why not use `Array#shift` for BFS queues?

Ruby arrays are efficient at appending and popping from the end, but repeatedly removing from the front with `shift` is comparatively expensive because remaining elements must be repositioned.

`SmartQueue` avoids that by keeping an internal head pointer and only compacting storage occasionally.

That makes it a better fit for:

- breadth-first search (BFS)
- level-order tree traversal
- graph traversal
- event/work queues
- producer/consumer style single-threaded pipelines
- general FIFO processing in scripts and apps

### Why `SmartStack` if `Array` already works well as a stack?

Ruby arrays already make very good stacks with `push` and `pop`. `SmartStack` exists mainly to provide:

- a small, explicit stack abstraction
- reverse-order `Enumerable` traversal from top to bottom
- a consistent companion API next to `SmartQueue`
- clearer intent in DFS and backtracking code

## Files

- `smartqueue.rb`
- `smartstack.rb`

## SmartQueue

`SmartQueue` is a FIFO queue with amortized efficient dequeue operations.

### Features

- `enq`, `enqueue`, `push`
- `deq`, `dequeue`, `shift`
- `peek`, `front`, `first`
- `last`
- `[]` indexed access relative to the logical queue front
- `each` for non-destructive iteration
- `drain` for destructive iteration
- `dup` support via `initialize_copy`
- configurable compaction threshold
- `clear`, `empty?`, `size`, `length`, `remaining`, `to_a`, `to_s`, `inspect`

### Public API

```ruby
q = SmartQueue.new
q.enq(10).enq(20).enq(30)

q.peek      # => 10
q.first     # => 10
q.last      # => 30
q[0]        # => 10
q[1]        # => 20
q[-1]       # => 30
q.size      # => 3
q.empty?    # => false

q.deq       # => 10
q.deq       # => 20
q.deq       # => 30
q.deq       # => nil
```

### Construction

```ruby
q = SmartQueue.new
q = SmartQueue.new([1, 2, 3])
q = SmartQueue.new(1..10)
q = SmartQueue.new([1, 2, 3], compact_threshold: 2048)
```

The `compact_threshold` controls when internal storage is compacted after enough dequeues have advanced the head.

Positive indexes are relative to the logical front of the queue. Negative indexes behave like Array indexing.

### Non-destructive iteration

`each` walks the logical queue from front to back without removing elements.

```ruby
q = SmartQueue.new([1, 2, 3])

q.each { |x| puts x }
# 1
# 2
# 3

q.to_a
# => [1, 2, 3]
```

Because `SmartQueue` includes `Enumerable`, you also get methods such as:

```ruby
q.map { |x| x * 2 }      # => [2, 4, 6]
q.select(&:odd?)         # => [1, 3]
q.any? { |x| x > 2 }     # => true
```

### Destructive iteration with `drain`

`drain` consumes the queue until empty.

```ruby
q = SmartQueue.new([1, 2, 3])

q.drain { |x| puts x }
# 1
# 2
# 3

q.empty?
# => true
```

This is useful when you explicitly want processing to consume the worklist.

### Duplication

`dup` creates an independent logical copy of the remaining queue contents.

```ruby
q1 = SmartQueue.new([1, 2, 3])
q1.deq

q2 = q1.dup

q1.to_a   # => [2, 3]
q2.to_a   # => [2, 3]

q2.enq(4)

q1.to_a   # => [2, 3]
q2.to_a   # => [2, 3, 4]
```

## SmartStack

`SmartStack` is a simple LIFO stack with top-oriented iteration.

### Features

- `push` and `<<`
- `pop`
- `peek`, `top`, `first`
- `[]` access, including slice form
- `each` from top to bottom
- `dup` support via `initialize_copy`
- `clear`, `empty?`, `size`, `length`, `to_a`, `to_s`, `inspect`

### Public API

```ruby
s = SmartStack.new
s.push(10).push(20).push(30)

s.peek      # => 30
s.top       # => 30
s.first     # => 30
s[0]        # => 10
s[-1]       # => 30
s[-2]       # => 20
s.size      # => 3

s.pop       # => 30
s.pop       # => 20
s.pop       # => 10
s.pop       # => nil
```

### Construction

```ruby
s = SmartStack.new
s = SmartStack.new([1, 2, 3])

s.peek      # => 3
```

### Iteration order

`each` yields from the top of the stack down to the bottom.

```ruby
s = SmartStack.new([1, 2, 3, 4])

s.each { |x| puts x }
# 4
# 3
# 2
# 1
```

That makes `Enumerable` methods read naturally from the current top:

```ruby
s.find(&:even?)      # => 4
s.take(2)            # => [4, 3]
```

### Duplication

```ruby
s1 = SmartStack.new([1, 2, 3])
s2 = s1.dup

s2.push(4)

s1.to_a   # => [1, 2, 3]
s2.to_a   # => [1, 2, 3, 4]
```

## Typical Use Cases

## 1. BFS on a binary tree

```ruby
class TreeNode
  attr_accessor :val, :left, :right

  def initialize(val = 0, left = nil, right = nil)
    @val = val
    @left = left
    @right = right
  end
end

def level_order(root)
  return [] unless root

  result = []
  queue = SmartQueue.new([root])

  until queue.empty?
    node = queue.deq
    result << node.val
    queue.enq(node.left)  if node.left
    queue.enq(node.right) if node.right
  end

  result
end
```

## 2. BFS traversal

When you want to inspect current queued items without consuming them:

```ruby
queue = SmartQueue.new
a = :a
b = :b
c = :c

queue.enq(a).enq(b).enq(c)

queue.each do |item|
  p item
end

queue.to_a
# => [:a, :b, :c]
```

## 3. DFS on a binary tree

```ruby
def preorder(root)
  return [] unless root

  result = []
  stack = SmartStack.new([root])

  until stack.empty?
    node = stack.pop
    result << node.val
    stack.push(node.right) if node.right
    stack.push(node.left)  if node.left
  end

  result
end
```

## 4. Graph BFS

```ruby
def bfs(graph, start)
  visited = { start => true }
  order = []
  queue = SmartQueue.new([start])

  until queue.empty?
    node = queue.deq
    order << node

    graph[node].each do |neighbor|
      next if visited[neighbor]
      visited[neighbor] = true
      queue.enq(neighbor)
    end
  end

  order
end
```

## 5. Graph DFS

```ruby
def dfs(graph, start)
  visited = {}
  order = []
  stack = SmartStack.new([start])

  until stack.empty?
    node = stack.pop
    next if visited[node]

    visited[node] = true
    order << node

    graph[node].reverse_each do |neighbor|
      stack.push(neighbor) unless visited[neighbor]
    end
  end

  order
end
```

## 6. Generic BFS with a block

This style lets the traversal manage the queue while your block defines the node-specific state transition.

```ruby
def bfs(root, acc)
  return false unless root

  queue = SmartQueue.new([[root, acc]])

  until queue.empty?
    node, acc = queue.deq
    acc, done = yield(node, acc)
    return true if done

    queue.enq([node.left, acc])  if node.left
    queue.enq([node.right, acc]) if node.right
  end

  false
end
```

### Example: Path Sum

```ruby
def has_path_sum(root, target)
  bfs(root, 0) do |node, sum|
    sum += node.val
    done = (sum == target && node.left.nil? && node.right.nil?)
    [sum, done]
  end
end
```

## 7. Generic DFS with a block

```ruby
def dfs(root, acc)
  return false unless root

  stack = SmartStack.new([[root, acc]])

  until stack.empty?
    node, acc = stack.pop
    acc, done = yield(node, acc)
    return true if done

    stack.push([node.right, acc]) if node.right
    stack.push([node.left, acc])  if node.left
  end

  false
end
```

### Example: Path Sum

```ruby
def has_path_sum(root, target)
  dfs(root, 0) do |node, sum|
    sum += node.val
    done = (sum == target && node.left.nil? && node.right.nil?)
    [sum, done]
  end
end
```

## 8. Backtracking / state exploration

```ruby
def subsets(nums)
  result = []
  stack = SmartStack.new([[0, []]])

  until stack.empty?
    index, current = stack.pop

    if index == nums.length
      result << current
      next
    end

    stack.push([index + 1, current])
    stack.push([index + 1, current + [nums[index]]])
  end

  result
end
```

## 9. Work queue / task processing

```ruby
queue = SmartQueue.new
queue.enq("download")
queue.enq("parse")
queue.enq("store")

queue.drain do |task|
  puts "Processing #{task}"
end
```

## Design Notes

### SmartQueue compaction strategy

`SmartQueue` stores all enqueued values in an array and tracks the logical front with `@head`.

On dequeue, it advances `@head` and compacts only when both of these are true:

- `@head >= compact_threshold`
- consumed prefix is at least half of the internal array

This keeps dequeue fast while preventing unbounded growth of unused front slots.

### Why `each` is non-destructive on SmartQueue

Destructive `each` can be surprising because `Enumerable` usually implies read-only traversal semantics. Keeping `each` non-destructive makes methods like `map`, `find`, and `select` behave naturally.

When you want destructive consumption, use `drain` explicitly.

### Iteration order difference

- `SmartQueue#each` yields front to back.
- `SmartStack#each` yields top to bottom.

This is intentional: each structure iterates in its natural processing order.

## Complexity

### SmartQueue

| Operation | Complexity |
|---|---:|
| `enq` / `push` / `enqueue` | O(1) amortized |
| `deq` / `shift` / `dequeue` | O(1) amortized |
| `peek` / `front` / `first` | O(1) |
| `last` | O(1) |
| `empty?` | O(1) |
| `size` / `length` / `remaining` | O(1) |
| `[]` with non-negative index | O(1) |
| `[]` with negative index | O(n) in the current implementation |
| `each` | O(n) |
| `drain` | O(n) total |
| `to_a` | O(n) |
| `clear` | O(1) |

`SmartQueue` achieves amortized O(1) dequeue by advancing a logical head index and compacting only occasionally.

### SmartStack

| Operation | Complexity |
|---|---:|
| `push` / `<<` | O(1) amortized |
| `pop` | O(1) |
| `peek` / `top` / `first` | O(1) |
| `empty?` | O(1) |
| `size` / `length` | O(1) |
| `[]` | O(1) |
| `[]` slice | O(k) |
| `each` | O(n) |
| `to_a` | O(n) |
| `clear` | O(1) |

## Benchmark

A queue implemented with repeated `Array#shift` can become costly for large FIFO workloads, because removing from the front is comparatively expensive.

`SmartQueue` avoids that by keeping a logical head index and compacting only occasionally.

Example benchmark:

```ruby
require "benchmark"
require_relative "smartqueue"

N = 200_000

Benchmark.bm(18) do |x|
  x.report("Array#shift") do
    q = []
    N.times { |i| q << i }
    N.times { q.shift }
  end

  x.report("SmartQueue#deq") do
    q = SmartQueue.new
    N.times { |i| q.enq(i) }
    N.times { q.deq }
  end
end
```

On large FIFO workloads, `SmartQueue` should scale much better than repeated `Array#shift`.

## Suggested Repository Layout

```text
ruby/
├── README.md
├── LICENSE
├── smartqueue.rb
└── smartstack.rb
```

## License

MIT License.

## Minimal Example

```ruby
require_relative "smartqueue"
require_relative "smartstack"

queue = SmartQueue.new([1, 2, 3])
stack = SmartStack.new([1, 2, 3])

p queue.deq      # => 1
p queue.to_a     # => [2, 3]

p stack.pop      # => 3
p stack.to_a     # => [1, 2]
```
