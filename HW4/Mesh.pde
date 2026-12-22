class Mesh {
    int NUM_VBOS=3;
    ArrayList<Vector3> verts=new ArrayList<Vector3>();
    ArrayList<Vector3> uvs=new ArrayList<Vector3>();
    ArrayList<Vector3> normals=new ArrayList<Vector3>();
    ArrayList<Triangle> triangles=new ArrayList<Triangle>();
    ArrayList<Vector4> tangents=new ArrayList<Vector4>();


    Mesh(String fname) {
        String[] fin=loadStrings(fname);
        for (int i=0; i<fin.length; i+=1) {
            String line=fin[i].trim();
            int commentIndex=line.indexOf('#');
            if (commentIndex!=-1) {
                line=line.substring(0, commentIndex).trim();
            }
            if (line.length()==0) {
                continue;
            }

            String[] s=line.split("\\s+");
            if (s[0].equals("v")) {
                verts.add(new Vector3(float(s[1]), float(s[2]), float(s[3])));
            } else if (s[0].equals("vt")) {
                uvs.add(new Vector3(float(s[1]), float(s[2]), 0));
            } else if (s[0].equals("vn")) {
                normals.add(new Vector3(float(s[1]), float(s[2]), float(s[3])));
            } else if (s[0].equals("c")) {
                int a, b, c=0;
                if (s[1].equals("*")) {
                    int v_ix=verts.size();
                    a=v_ix-2;
                    b=v_ix-1;
                    c=v_ix;
                } else {
                    a=int(s[1]);
                    b=int(s[2]);
                    c=int(s[3]);
                }
                Vector3 v1=verts.get(a-1);
                Vector3 v2=verts.get(b-1);
                Vector3 v3=verts.get(c-1);
            } else if (s[0].equals("f")) {
                if (s.length < 4) {
                    throw new IllegalArgumentException("OBJ face has fewer than three vertices at line " + (i + 1));
                }

                int vertexCount=s.length-1;
                int[] vertexIndices=new int[vertexCount];
                int[] uvIndices=new int[vertexCount];
                int[] normalIndices=new int[vertexCount];
                for (int j=0; j<vertexCount; j++) {
                    String[] indices=s[j+1].split("/", -1);
                    if (indices.length > 3 || indices[0].length() == 0) {
                        throw new IllegalArgumentException("Invalid OBJ face vertex at line " + (i + 1));
                    }
                    vertexIndices[j]=parseObjIndex(indices[0], verts.size(), "vertex", i + 1);
                    uvIndices[j]=(indices.length > 1 && indices[1].length() > 0)
                            ? parseObjIndex(indices[1], uvs.size(), "UV", i + 1) : -1;
                    normalIndices[j]=(indices.length > 2 && indices[2].length() > 0)
                            ? parseObjIndex(indices[2], normals.size(), "normal", i + 1) : -1;
                }

                for (int j=1; j<vertexCount-1; j++) {
                    addFace(
                            vertexIndices[0], uvIndices[0], normalIndices[0],
                            vertexIndices[j], uvIndices[j], normalIndices[j],
                            vertexIndices[j+1], uvIndices[j+1], normalIndices[j+1]);
                }
            }
        }
        if(normals.size()==0)calcNormal();
    }

    int parseObjIndex(String value, int elementCount, String elementName, int lineNumber) {
        int objIndex=Integer.parseInt(value);
        int index=(objIndex > 0) ? objIndex-1 : elementCount+objIndex;
        if (objIndex == 0 || index < 0 || index >= elementCount) {
            throw new IllegalArgumentException(
                    "Invalid OBJ " + elementName + " index " + objIndex + " at line " + lineNumber);
        }
        return index;
    }

    void calcTangent() {
        Vector3[] tangent=new Vector3[verts.size()];
        Vector3[] bitangent=new Vector3[verts.size()];
        for (int i=0; i<tangent.length; i+=1) {
            tangent[i]=new Vector3();
            bitangent[i]=new Vector3();
        }
        for (int i=0; i<triangles.size(); i+=1) {
            int i0 = triangles.get(i).triangle[0];
            int i1 = triangles.get(i).triangle[1];
            int i2 = triangles.get(i).triangle[2];
            Vector3 p0 = verts.get(i0);
            Vector3 p1 = verts.get(i1);
            Vector3 p2 = verts.get(i2);
            Vector3 w0 = uvs.get(i0);
            Vector3 w1 = uvs.get(i1);
            Vector3 w2 = uvs.get(i2);

            Vector3 e1=p1.sub(p0);
            Vector3 e2=p2.sub(p0);
            float x1=w1.x-w0.x;
            float x2=w2.x-w0.x;
            float y1=w1.y-w0.y;
            float y2=w2.y-w0.y;

            float r=1.0/(x1*y2-x2*y1);
            Vector3 t=((e1.mult(y2)).sub(e2.mult(y1))).mult(r);
            Vector3 b=((e2.mult(x1)).sub(e1.mult(x2))).mult(r);

            tangent[i0]=tangent[i0].add(t);
            tangent[i1]=tangent[i1].add(t);
            tangent[i2]=tangent[i2].add(t);

            bitangent[i0]=bitangent[i0].add(b);
            bitangent[i1]=bitangent[i1].add(b);
            bitangent[i2]=bitangent[i2].add(b);
        }

        for (int i=0; i<verts.size(); i+=1) {
            Vector3 t=tangent[i];
            Vector3 b=bitangent[i];
            Vector3 n=normals.get(i);

            Vector4 tan=new Vector4((t.sub(n.mult(Vector3.dot(n, t)))).unit_vector(), 0);
            tan.w=(Vector3.dot(Vector3.cross(n, t), b)<0.0)?-1.0:1.0;
            tangents.add(tan);
        }
    }

    void calcNormal() {
        Vector3[] normal = new Vector3[verts.size()];
        for (int i=0; i<normal.length; i+=1) {
            normal[i] = new Vector3();
        }
        for (int i=0; i<triangles.size(); i+=1) {
            for (int j=0; j<3; j+=1) {
                normal[triangles.get(i).triangle[j]].plus(triangles.get(i).normal[j]);
            }
        }

        for (int i=0; i<normal.length; i+=1) {
            normals.add(normal[i].unit_vector());
        }
        for (int i=0; i<triangles.size(); i+=1) {
            for (int j=0; j<3; j+=1) {
                triangles.get(i).normal[j] = normals.get(triangles.get(i).triangle[j]);
            }
        }
    }

    void Draw() {
    }
    void debudDraw() {
    }


    void addFace(int a, int at, int an, int b, int bt, int bn, int c, int ct, int cn) {
        int[] vertexIndices={a, b, c};
        int[] uvIndices={at, bt, ct};
        int[] normalIndices={an, bn, cn};
        Vector3[] vs={verts.get(a), verts.get(b), verts.get(c)};
        Vector3 faceNormal=Vector3.cross(Vector3.sub(vs[1], vs[0]), Vector3.sub(vs[2], vs[0]));
        if (faceNormal.norm() > 1e-8f) {
            faceNormal.normalize();
        }

        Vector3[] faceNormals=new Vector3[3];
        Vector3[] faceUvs=new Vector3[3];
        for (int i=0; i<3; i++) {
            faceNormals[i]=(normalIndices[i] >= 0)
                    ? normals.get(normalIndices[i]) : faceNormal.copy();
            faceUvs[i]=(uvIndices[i] >= 0) ? uvs.get(uvIndices[i]) : null;
        }
        triangles.add(new Triangle(vs, faceUvs, faceNormals, vertexIndices));
    }


    @Override
        public String toString() {
        int c=1;
        String s=new String();
        for (Triangle t : triangles) {
            s+="Trangle"+ c+++":\n";
            s+=t.toString();
        }
        return s;
    }
}

class Triangle {
    Vector3[] verts;
    Vector3[] uvs;
    Vector3[] normal;
    int[] triangle;
    Triangle(Vector3[] verts, Vector3[] uvs, Vector3[] normal, int[] triangle) {
        this.verts=verts;
        this.uvs=uvs;
        this.normal=normal;
        this.triangle=triangle;
    }

    @Override
        public String toString() {
        String s="Vertices: \n";
        for (Vector3 v : verts) {
            s+=v.toString()+"\n";
        }
        s+="Uvs: \n";
        for (Vector3 v : uvs) {
            s+=v.toString()+"\n";
        }
        return s;
    }
}
