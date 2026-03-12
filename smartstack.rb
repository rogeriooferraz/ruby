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

class SmartStack
  include Enumerable

  def initialize(enum = nil)
    @data = []
    enum&.each { |v| @data << v }
  end

  def initialize_copy(other)
    super
    @data = other.to_a
  end

  def push(value)
    @data << value
    self
  end
  alias << push

  def pop
    @data.pop
  end

  def peek
    @data[-1]
  end
  alias top peek
  alias first peek

  def [](index, length = nil)
    length.nil? ? @data[index] : @data[index, length]
  end

  def empty?
    @data.empty?
  end

  def size
    @data.size
  end
  alias length size

  def clear
    @data.clear
    self
  end

  def each
    return enum_for(:each) unless block_given?
    i = @data.length - 1
    while i >= 0
      yield @data[i]
      i -= 1
    end
    self
  end

  def to_a
    @data.dup
  end

  def to_s
    to_a.to_s
  end

  def inspect
    "#<#{self.class}: #{to_a.inspect}>"
  end
end
