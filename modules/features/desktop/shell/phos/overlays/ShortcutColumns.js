.pragma library

function stacked(heights, start, end, gap) {
    let sum = 0;
    for (let index = start; index < end; index++)
        sum += heights[index];
    return sum + gap * Math.max(0, end - start - 1);
}

function balanced(heights, count, gap) {
    const total = heights.length;
    if (total === 0)
        return { tallest: 0, columns: [] };
    const columns = Math.min(count, total);
    const best = [Array.from({ length: total + 1 }, (_, end) => end === 0 ? 0 : Infinity)];
    const starts = [[]];
    for (let column = 1; column <= columns; column++) {
        best.push([]);
        starts.push([]);
        for (let end = 0; end <= total; end++) {
            best[column][end] = Infinity;
            for (let start = column - 1; start < end; start++) {
                const tallest = Math.max(best[column - 1][start], stacked(heights, start, end, gap));
                if (tallest <= best[column][end]) {
                    best[column][end] = tallest;
                    starts[column][end] = start;
                }
            }
        }
    }
    const grouped = [];
    for (let column = columns, end = total; column > 0; column--) {
        const start = starts[column][end];
        grouped.unshift(Array.from({ length: end - start }, (_, offset) => start + offset));
        end = start;
    }
    return { tallest: best[columns][total], columns: grouped };
}

function fitted(heights, gap, roomHeight, mostColumns) {
    for (let count = 1; count < mostColumns; count++) {
        const candidate = balanced(heights, count, gap);
        if (candidate.tallest <= roomHeight)
            return candidate;
    }
    return balanced(heights, Math.max(1, mostColumns), gap);
}

function placed(heights, columns, gap) {
    const places = [];
    columns.forEach((members, column) => {
        let y = 0;
        for (const index of members) {
            places[index] = { column: column, y: y };
            y += heights[index] + gap;
        }
    });
    return places;
}
