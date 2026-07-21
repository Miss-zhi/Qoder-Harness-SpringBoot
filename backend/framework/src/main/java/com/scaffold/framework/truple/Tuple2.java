/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.framework.truple;

import java.util.Objects;

public class Tuple2<T1, T2> {

    private final T1 item1;
    private final T2 item2;

    public Tuple2(T1 item1, T2 item2) { this.item1 = item1; this.item2 = item2; }
    public static <T1, T2> Tuple2<T1, T2> of(T1 item1, T2 item2) { return new Tuple2<>(item1, item2); }
    public T1 get1() { return item1; }
    public T2 get2() { return item2; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Tuple2)) return false;
        Tuple2<?,?> other = (Tuple2<?,?>) o;
        return Objects.equals(this.item1, other.item1) && Objects.equals(this.item2, other.item2);
    }

    @Override
    public int hashCode() { return Objects.hash(item1, item2); }

    @Override
    public String toString() { return "Tuple2(" + item1 + ", " + item2 + ")"; }
}