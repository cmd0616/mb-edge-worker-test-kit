// 内存 KV 存储：模拟边缘运行时的键值缓存。

/// KV 条目。
#derive(Eq)
pub struct KvEntry {
  key : String
  value : String
  expiration : Int
}

/// 内存 KV 存储。
pub struct MemoryKv {
  entries : Array[KvEntry]
  mut default_ttl : Int
}

/// 创建空 KV 存储。
pub fn MemoryKv::new() -> MemoryKv {
  { entries: [], default_ttl: 3600 }
}

/// 设置默认 TTL。
pub fn MemoryKv::with_ttl(self : MemoryKv, ttl : Int) -> MemoryKv {
  self.default_ttl = ttl
  self
}

/// 写入键值。
pub fn MemoryKv::set(self : MemoryKv, key : String, value : String) -> Unit {
  let index = self.index_of(key)
  let entry = KvEntry::{ key: key, value: value, expiration: self.default_ttl }
  if index < 0 {
    self.entries.push(entry)
  } else {
    self.entries[index] = entry
  }
}

/// 设置带过期时间的键值。
pub fn MemoryKv::set_with_ttl(self : MemoryKv, key : String, value : String, ttl : Int) -> Unit {
  let index = self.index_of(key)
  let entry = KvEntry::{ key: key, value: value, expiration: ttl }
  if index < 0 {
    self.entries.push(entry)
  } else {
    self.entries[index] = entry
  }
}

/// 读取键值。
pub fn MemoryKv::get(self : MemoryKv, key : String) -> String? {
  let index = self.index_of(key)
  if index < 0 {
    None
  } else {
    Some(self.entries[index].value)
  }
}

/// 读取键值，缺失时返回默认值。
pub fn MemoryKv::get_or(self : MemoryKv, key : String, fallback : String) -> String {
  match self.get(key) {
    Some(value) => value
    None => fallback
  }
}

/// 删除键值。
pub fn MemoryKv::delete(self : MemoryKv, key : String) -> Bool {
  let index = self.index_of(key)
  if index < 0 {
    false
  } else {
    let _ = self.entries.remove(index)
    true
  }
}

/// 判断键是否存在。
pub fn MemoryKv::has(self : MemoryKv, key : String) -> Bool {
  self.index_of(key) >= 0
}

/// 查找键的索引。
fn MemoryKv::index_of(self : MemoryKv, key : String) -> Int {
  let mut i = 0
  while i < self.entries.length() {
    if self.entries[i].key == key {
      return i
    }
    i += 1
  }
  -1
}

/// 统计条目数量。
pub fn MemoryKv::len(self : MemoryKv) -> Int {
  self.entries.length()
}

/// 判断是否为空。
pub fn MemoryKv::is_empty(self : MemoryKv) -> Bool {
  self.entries.length() == 0
}

/// 清空存储。
pub fn MemoryKv::clear(self : MemoryKv) -> Unit {
  self.entries.clear()
}

/// 列出所有键。
pub fn MemoryKv::keys(self : MemoryKv) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    result.push(entry.key)
  }
  result
}

/// 按过期时间清理条目。
pub fn MemoryKv::expire_before(self : MemoryKv, now : Int) -> Int {
  let before = self.entries.length()
  let mut i = 0
  while i < self.entries.length() {
    if self.entries[i].expiration <= now {
      let _ = self.entries.remove(i)
    } else {
      i += 1
    }
  }
  before - self.entries.length()
}

/// KV 存储摘要。
pub fn MemoryKv::summary(self : MemoryKv) -> String {
  "entries=" + self.entries.length().to_string() + " default_ttl=" + self.default_ttl.to_string()
}
