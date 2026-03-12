=begin
Copyright (c) 2026 Rogerio O. Ferraz <rogerio.o.ferraz@gmail.com>

MIT License

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
=end

class SmartQueue
  include Enumerable

  COMPACT_THRESHOLD = 1024

  def initialize(enum = nil, compact_threshold: COMPACT_THRESHOLD)
    @data = []
    @head = 0
    @compact_threshold = compact_threshold
    enum&.each { |v| @data << v }
  end

  def initialize_copy(other)
    super
    @data = other.to_a.dup
    @head = 0
    @compact_threshold = other.instance_variable_get(:@compact_threshold)
  end

  def enq(value)
    @data << value
    self
  end
  alias enqueue enq
  alias push enq

  def deq
    return nil if empty?
    value = @data[@head]
    @head += 1
    compact_if_needed if @head >= @compact_threshold
    value
  end
  alias dequeue deq
  alias shift deq

  def empty?
    @head >= @data.length
  end

  def length
    @data.length - @head
  end
  alias size length
  alias remaining length

  def peek
    return nil if empty?
    @data[@head]
  end
  alias front peek
  alias first peek

  def last
    return nil if empty?
    @data[-1]
  end

  def [](index)
    return nil unless index.is_a?(Integer)

    if index >= 0
      @data[@head + index]
    else
      to_a[index]
    end
  end

  def each
    return enum_for(:each) unless block_given?
    i = @head
    while i < @data.length
      yield @data[i]
      i += 1
    end
    self
  end

  def drain
    return enum_for(:drain) unless block_given?
    yield deq until empty?
    self
  end

  def clear
    @data.clear
    @head = 0
    self
  end

  def to_a
    @data[@head..] || []
  end

  def to_s
    to_a.to_s
  end

  def inspect
    "#<#{self.class}: #{to_a.inspect}>"
  end

  private

  def compact_if_needed
    if @head >= @data.length
      @data.clear
      @head = 0
      return
    end

    return if @head < @compact_threshold
    return if @head * 2 < @data.length

    @data = @data[@head..] || []
    @head = 0
  end
end
