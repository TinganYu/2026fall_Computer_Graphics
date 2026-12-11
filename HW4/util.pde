public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {
    // TODO HW2
    // You need to check the coordinate p(x,v) if inside the vertexes. 
    Vector3[] bounds = findBoundBox(vertexes);
    if (x > bounds[1].x || x < bounds[0].x || y > bounds[1].y || y < bounds[0].y)
        return false;

    boolean inside = false;
    int j = vertexes.length - 1;
    for (int i = 0; i < vertexes.length; i++) {
        float xi = vertexes[i].x;
        float yi = vertexes[i].y;
        float xj = vertexes[j].x;
        float yj = vertexes[j].y;

        if ((y > yi) != (y > yj) && yi != yj) {
            float xIntersect = xi + (y - yi) * (xj - xi) / (yj - yi);
            if (x > xIntersect)
                inside = !inside;
        }
        j = i;
    }
    return inside;
}

public Vector3[] findBoundBox(Vector3[] v) {
    Vector3 recordminV = new Vector3(1.0 / 0.0);
    Vector3 recordmaxV = new Vector3(-1.0 / 0.0);
    // TODO HW2
    // You need to find the bounding box of the vertexes v.
    float minX = v[0].x;
    float minY = v[0].y;
    float maxX = v[0].x;
    float maxY = v[0].y;
    for (int i = 1; i < v.length; i++) {
        minX = min(minX, v[i].x);
        minY = min(minY, v[i].y);
        maxX = max(maxX, v[i].x);
        maxY = max(maxY, v[i].y);
    }
    recordminV = new Vector3(minX, minY, 0);
    recordmaxV = new Vector3(maxX, maxY, 0);
    Vector3[] result = { recordminV, recordmaxV };
    return result;
}

public Vector3[] Sutherland_Hodgman_algorithm(Vector3[] points, Vector3[] boundary) {
    ArrayList<Vector3> input = new ArrayList<Vector3>();
    ArrayList<Vector3> output = new ArrayList<Vector3>();
    for (int i = 0; i < points.length; i += 1) {
        input.add(points[i]);
    }

    // TODO HW2
    // You need to implement the Sutherland Hodgman Algorithm in this section.
    // The function you pass 2 parameter. One is the vertexes of the shape "points".
    // And the other is the vertexes of the "boundary".
    // The output is the vertexes of the polygon.
    int j = boundary.length - 1;
    for (int i = 0; i < boundary.length; i++) {
        Vector3 edgeStart = boundary[i];
        Vector3 edgeEnd = boundary[j];
        float edgeX = edgeEnd.x - edgeStart.x;
        float edgeY = edgeEnd.y - edgeStart.y;

        for (int k = 0; k < input.size(); k++) {
            int next = (k + 1) % input.size();
            Vector3 start = input.get(k);
            Vector3 end = input.get(next);
            float startSide = edgeX * (start.y - edgeStart.y) - edgeY * (start.x - edgeStart.x);
            float endSide = edgeX * (end.y - edgeStart.y) - edgeY * (end.x - edgeStart.x);

            if (startSide >= 0 && endSide >= 0) {
                output.add(end);
            } else if (startSide >= 0 && endSide < 0) {
                float dx = end.x - start.x;
                float dy = end.y - start.y;
                float t = ((edgeStart.x - start.x) * edgeY - (edgeStart.y - start.y) * edgeX)
                        / (dx * edgeY - dy * edgeX);
                output.add(new Vector3(start.x + t * dx, start.y + t * dy, 0));
            } else if (startSide < 0 && endSide >= 0) {
                float dx = end.x - start.x;
                float dy = end.y - start.y;
                float t = ((edgeStart.x - start.x) * edgeY - (edgeStart.y - start.y) * edgeX)
                        / (dx * edgeY - dy * edgeX);
                output.add(new Vector3(start.x + t * dx, start.y + t * dy, 0));
                output.add(end);
            }
        }

        input.clear();
        input.addAll(output);
        output.clear();
        j = i;
    }
    output = input;

    Vector3[] result = new Vector3[output.size()];
    for (int i = 0; i < result.length; i += 1) {
        result[i] = output.get(i);
    }
    return result;
}

public float getDepth(float x, float y, Vector3[] vertex) {
    // TODO HW3
    // You need to calculate the depth (z) in the triangle (vertex) based on the
    // positions x and y. and return the z value;
    Vector3 edge1 = Vector3.sub(vertex[1], vertex[0]);
    Vector3 edge2 = Vector3.sub(vertex[2], vertex[0]);
    Vector3 normal = Vector3.cross(edge1, edge2);
    if (abs(normal.z) < 0.000001f)
        return Float.MAX_VALUE;

    float d = -(normal.x * vertex[0].x + normal.y * vertex[0].y + normal.z * vertex[0].z);
    return -(normal.x * x + normal.y * y + d) / normal.z;
}


float cross2D(Vector3 u, Vector3 v) { //因為再計算的時候，P是平面上頂點，(rx,ry,z=0)，所以平面計算的時候不會用到z
    return u.x * v.y - u.y * v.x;
}

float[] barycentric(Vector3 P, Vector4[] verts) {
    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.
    // Please notice that you should use Perspective-Correct Interpolation otherwise
    // you will get wrong answer.
    //  barycentric coordinates: 未矯正前 \alpha, \beta, \gamma 加起來會是1

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    Vector4 AW = verts[0]; // 保留 w 值 (x,y,z,w)
    Vector4 BW = verts[1];
    Vector4 CW = verts[2];

    // 1. 算 2D (x, y) 螢幕平面上的面積比例
    Vector3 AB = Vector3.sub(B, A);
    Vector3 AC = Vector3.sub(C, A);
    Vector3 BC = Vector3.sub(C, B);
    Vector3 CA = Vector3.sub(A, C);
    Vector3 BP = Vector3.sub(P, B);
    Vector3 CP = Vector3.sub(P, C);

    float areaABC = cross2D(AB, AC);

    // 避免三點共線導致除以 0
    if (abs(areaABC) < 1e-6f) {
        return new float[] { 1.0f / 3.0f, 1.0f / 3.0f, 1.0f / 3.0f };
    }

    // 對邊配對：BCP 缺 A -> 對應 A 的權重；CAP 缺 B -> 對應 B 的權重
    float a = cross2D(BC, BP) / areaABC;
    float b = cross2D(CA, CP) / areaABC;
    float g = 1.0f - a - b; //他們的合會是1

    // 2. 透視校正：各自除以 w，再重新讓總和變回 1
    float aw = a / AW.w;
    float bw = b / BW.w;
    float cw = g / CW.w;
    float sum = aw + bw + cw;

    float corrA = aw / sum;  //重新正規化，算出真正重心座標
    float corrB = bw / sum;
    float corrC = cw / sum;

    float[] result = { corrA, corrB, corrC };
    return result;
}
Vector3 interpolation(float[] abg, Vector3[] v) {
    return v[0].mult(abg[0]).add(v[1].mult(abg[1])).add(v[2].mult(abg[2]));
}

Vector4 interpolation(float[] abg, Vector4[] v) {
    return v[0].mult(abg[0]).add(v[1].mult(abg[1])).add(v[2].mult(abg[2]));
}

float interpolation(float[] abg, float[] v) {
    return v[0] * abg[0] + v[1] * abg[1] + v[2] * abg[2];
}
