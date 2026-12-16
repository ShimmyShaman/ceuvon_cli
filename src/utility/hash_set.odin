
/*
 *     Copyright 2012 Couchbase, Inc.
 *
 *   Licensed under the Apache License, Version 2.0 (the "License");
 *   you may not use this file except in compliance with the License.
 *   You may obtain a copy of the License at
 *
 *       http://www.apache.org/licenses/LICENSE-2.0
 *
 *   Unless required by applicable law or agreed to in writing, software
 *   distributed under the License is distributed on an "AS IS" BASIS,
 *   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *   See the License for the specific language governing permissions and
 *   limitations under the License.
 */
 
 /* Adapted (mostly translated to ODIN) from https://github.com/avsej/hashset.c */
// TODO: Adhere properly to the Apache License, Version 2.0 (the "License")?
package utility

import "core:fmt"

// / #### Usage ####
// / #include "hashset.h"

// / char *foo = "foo";
// / char *missing = "missing";
// / hashset_t set = hashset_create();

// / if (set == NULL) {
// / 	fprintf(stderr, "failed to create hashset instance\n");
// / 	abort();
// / }

// / hashset_add(set, foo);
// / assert(hashset_is_member(set, foo) == 1);
// / assert(hashset_is_member(set, missing) == 0);
 
PRIME_1 :: 73
PRIME_2 :: 5009

HashSet :: struct {
    nbits: u32,
    mask: int,

    capacity: int,
    items: []int,
    nitems: int,
    n_deleted_items: int,
}

hashset_create :: proc() -> (hs: ^HashSet) {
  hs = new(HashSet)

  hs.nbits = 3
  hs.capacity = 1 << hs.nbits
  hs.mask = 7
  hs.items = make([]int, 8)
  hs.nitems = 0
  hs.n_deleted_items = 0

  return
}

hashset_len :: proc(hs: ^HashSet) -> int {
  return hs.nitems
}

_hashset_destroy_set :: proc(hs: ^HashSet) {
  delete_slice((hs).items)
  free(hs)
}

_hashset_destroy_ref :: proc(hs: ^^HashSet) {
  _hashset_destroy_set(hs^)
  hs^ = nil
}

hashset_destroy :: proc {
  _hashset_destroy_set,
  _hashset_destroy_ref,
}

_hashset_add_member :: proc(hashset: ^HashSet, item: int, loc := #caller_location) -> (result: int = 1) {

  if item == 0 || item == 1 {
    result = -1
    return
  }

  ii := hashset.mask & (PRIME_1 * item)

  for {
    if hashset.items[ii] == 0 || hashset.items[ii] == 1 do break

    if hashset.items[ii] == item {
      result = 0
      return
    }

    ii = hashset.mask & (ii + PRIME_2)
  }

  hashset.nitems += 1
  if hashset.items[ii] == 1 {
    hashset.n_deleted_items -= 1
  }
  hashset.items[ii] = item

  return
}
 
_maybe_rehash :: proc(hashset: ^HashSet, loc := #caller_location) {
  if hashset.nitems + hashset.n_deleted_items >= auto_cast (cast(f32) hashset.capacity * 0.85) {
    old_items := hashset.items
    old_capacity := hashset.capacity
    hashset.nbits += 1
    hashset.capacity = 1 << hashset.nbits
    hashset.mask = hashset.capacity - 1
    hashset.items = make([]int, hashset.capacity)
    hashset.nitems = 0
    hashset.n_deleted_items = 0
    for ii := 0; ii < old_capacity; ii += 1 {
      _hashset_add_member(hashset, old_items[ii], loc)
    }
    delete_slice(old_items)
  }
}
 
HASHSET_ADD_SUPPRESS_PANIC :: false
/*
 * hashset_add() returns 1 if the item was added, 0 if it exists already, -1 if the item is unhashable
 */
hashset_add :: proc(hashset: ^HashSet, item: int, loc := #caller_location) -> (result: int) {
  result = _hashset_add_member(hashset, item, loc)
  when !HASHSET_ADD_SUPPRESS_PANIC {
    if result == -1 {
      fmt.eprintln("ERROR> hash_set.odin, Incorrect Usage:hashset_add: item is unhashable.", "caller_location:", loc, "item:", item)
      assert(false, "hashset_add: item is unhashable")
    }
  }
  _maybe_rehash(hashset, loc)
  return
}

hashset_remove :: proc(hashset: ^HashSet, item: int) -> (result: int) {

  ii := hashset.mask & (PRIME_1 * item)

  for hashset.items[ii] != 0 {
    if hashset.items[ii] == item {
      hashset.items[ii] = 1
      hashset.nitems -= 1
      hashset.n_deleted_items += 1
      result = 1
      return
    }

    ii = hashset.mask & (ii + PRIME_2)
  }

  return
}

hashset_contains :: proc(hashset: ^HashSet, item: int) -> (result: bool) {
  ii := hashset.mask & (PRIME_1 * item)

  for hashset.items[ii] != 0 {
    if hashset.items[ii] == item {
      result = true
      return
    }

    ii = hashset.mask & (ii + PRIME_2)
  }

  return
}